"""A fake AWS behind the real AWS CLI (awscli==1.46.3), for the tests of f2-short-run. Same way as lab/rtl-fpga/f2-exchange-prep/aws/tests/fake_aws.py,
from which it comes: the CLI parses and checks the arguments and prints the answers; only the call over the network is replaced.
State in $FAKE_AWS/state.json; the time is the real one plus $FAKE_AWS/clock seconds (bin/sleep moves it, bin/date reads it).

What the tests can set in the state: zones; alarm_mode (what happens when the alarm fires: works | dead | fails | lies | self_off | odd | manual | ignored | silent); points (measures of the
machine that AWS has; None: one every 5 minutes); alarm_refused, alarm_patch (another configuration), immortal, truncate (lines lost by the console); off_minutes (how long a machine stays "shutting-down"); action_text (how the
history names the action). An hour after its end AWS forgets a machine, and its console with it.
FAKE_FAIL="<Operation or *>:<n>:<Code>[:after]": the n-th call of that operation fails ("after": the work is done, the answer lost).
FAKE_KILL=<n>: the n-th call of all (or FAKE_KILL=<Operation>: the first one) is done, and then the whole process group is killed: the page of CloudShell closes there."""
import base64
import datetime
import fcntl
import glob
import json
import os
import re
import signal
import socket
import sys
import time

from awscli import clidriver                                              # first: it puts its own botocore on the path
import botocore.client as client
import botocore.loaders as loaders

HOME = os.environ.get("FAKE_AWS", "")
PATH = os.path.join(HOME, "state.json")
ACTION = "arn:aws:automate:us-east-1:ec2:terminate"
NEW = {"machines": {}, "volumes": {}, "alarms": {}, "calls": {}, "log": [], "serial": 0, "zones": {"us-east-1a": "no room", "us-east-1b": "room"},
       "service_role": True, "alarm_mode": "works", "points": None, "truncate": 0, "off_minutes": 3, "action_text": ACTION, "history": []}


class Refused(Exception):
    def __init__(self, code, message=""):
        self.code, self.message = code, message or code


def need(condition, code, message=""):
    if not condition:
        raise Refused(code, message)


def now():
    try:
        return time.time() + float(open(os.path.join(HOME, "clock")).read() or 0)
    except FileNotFoundError:
        return time.time()


def stamp(seconds=None):
    """The CLI hands dates on as the text of the answer."""
    return datetime.datetime.fromtimestamp(seconds or now(), datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S+00:00")


def check_values(shape, value, where):
    """Enumerations: the CLI does not check them, AWS does."""
    if shape.type_name == "structure":
        for k, v in value.items():
            check_values(shape.members[k], v, f"{where}.{k}")
    elif shape.type_name == "list":
        for v in value:
            check_values(shape.member, v, where)
    elif shape.type_name == "string" and getattr(shape, "enum", None):
        need(value in shape.enum, "InvalidParameterValue", f"{where}: '{value}' is not one of {shape.enum}")


def tags(p, kind=None):
    if kind:
        p = next((s for s in p.get("TagSpecifications", []) if s["ResourceType"] == kind), {})
    return {t["Key"]: t["Value"] for t in p.get("Tags", [])}


def matches(item, filters, known):
    for f in filters or []:
        name, values = f["Name"], f["Values"]
        if name.startswith("tag:"):
            ok = item["tags"].get(name[4:]) in values
        else:
            need(name in known, "InvalidParameterValue", f"The filter '{name}' is invalid")
            ok = item[known[name]] in values
        if not ok:
            return False
    return True


def GetRole(st, p):
    need(p["RoleName"] == "AWSServiceRoleForCloudWatchEvents" and st["service_role"], "NoSuchEntity", "The role cannot be found.")
    return {"Role": {"RoleName": p["RoleName"], "Path": "/", "RoleId": "AROA0000000000000000", "Arn": "arn:aws:iam::111122223333:role/x", "CreateDate": stamp()}}


def CreateServiceLinkedRole(st, p):
    need(p["AWSServiceName"] == "events.amazonaws.com", "InvalidInput")
    st["service_role"] = True
    return {}


# ---------------------------------------------------------------- EC2
def DescribeImages(st, p):
    need(p["ImageIds"] == ["ami-00a9175da40155cbe"], "InvalidAMIID.NotFound")
    return {"Images": [{"ImageId": p["ImageIds"][0], "Name": "FPGA Developer AMI(Rocky) - 1.19.5-prod", "RootDeviceName": "/dev/sda1",
                        "BlockDeviceMappings": [{"DeviceName": "/dev/sda1", "Ebs": {"VolumeSize": 120, "VolumeType": "gp2"}}]}]}


def DescribeVpcs(st, p):
    return {"Vpcs": [{"VpcId": "vpc-0abc", "IsDefault": True}]}


def DescribeSubnets(st, p):
    zone = next(f["Values"][0] for f in p["Filters"] if f["Name"] == "availability-zone")
    return {"Subnets": [{"SubnetId": "subnet-" + zone, "AvailabilityZone": zone}]}


def DescribeInstanceTypeOfferings(st, p):
    need(p["Filters"][0] == {"Name": "instance-type", "Values": ["f2.6xlarge"]}, "InvalidParameterValue")
    return {"InstanceTypeOfferings": [{"InstanceType": "f2.6xlarge", "Location": z, "LocationType": "availability-zone"} for z in st["zones"]]}


def RunInstances(st, p):
    need(p["ImageId"] == "ami-00a9175da40155cbe" and p["InstanceType"] == "f2.6xlarge" and p["MinCount"] == p["MaxCount"] == 1, "InvalidParameterValue")
    need("IamInstanceProfile" not in p and "KeyName" not in p and "SecurityGroupIds" not in p, "TestFailed", "a role, a key or a door that nobody asked for")
    need(p["InstanceInitiatedShutdownBehavior"] == "terminate", "TestFailed", "the machine would stay after a shutdown")
    disk = p["BlockDeviceMappings"][0]
    need(disk["DeviceName"] == "/dev/sda1" and disk["Ebs"]["DeleteOnTermination"], "TestFailed", "the disk would stay")
    data = p["UserData"]
    try:
        data = base64.b64decode(data, validate=True)
    except ValueError:
        data = data.encode() if isinstance(data, str) else data
    need(len(data) <= 16384, "InvalidUserData.Malformed")
    need(len(p["ClientToken"]) <= 64, "InvalidParameterValue")
    need(not st.get("no_subscription"), "OptInRequired")
    need(not p.get("DryRun"), "DryRunOperation", "Request would have succeeded, but DryRun flag is set.")
    for i, m in st["machines"].items():
        if m["token"] == p["ClientToken"]:
            return {"Instances": [{"InstanceId": i}]}
    need(not st.get("quota"), "VcpuLimitExceeded")
    need(st["zones"][p["SubnetId"][7:]] == "room", "InsufficientInstanceCapacity")
    st["serial"] += 1
    i = "i-%017x" % st["serial"]
    with open(os.path.join(HOME, "user-data.sh"), "wb") as f:
        f.write(data)
    st["machines"][i] = {"state": "running", "launch": now(), "tags": tags(p, "instance"), "token": p["ClientToken"], "id": i}
    st["volumes"]["vol-" + i] = {"tags": tags(p, "volume"), "machine": i}
    return {"Instances": [{"InstanceId": i}]}


def DescribeInstances(st, p):
    for i in p.get("InstanceIds", []):
        need(i in st["machines"] and not st.get("forgotten"), "InvalidInstanceID.NotFound", f"The instance ID '{i}' does not exist")
    found = [m for i, m in st["machines"].items() if i in p.get("InstanceIds", [i]) and matches(m, p.get("Filters"), {"instance-state-name": "state"})]
    return {"Reservations": [{"Instances": [{
        "InstanceId": m["id"], "State": {"Name": m["state"], "Code": 16}, "LaunchTime": stamp(m["launch"]), "InstanceType": "f2.6xlarge",
        "Tags": [{"Key": k, "Value": v} for k, v in m["tags"].items()], "StateTransitionReason": m.get("transition", ""),
        **({"StateReason": {"Code": m["reason"], "Message": m["reason"]}} if m.get("reason") else {})}]} for m in found]}


def off(st, i, reason, when=None):
    m = st["machines"][i]
    if m["state"] not in ("terminated", "shutting-down"):
        date = datetime.datetime.fromtimestamp(when or now(), datetime.timezone.utc).strftime("%Y-%m-%d %H:%M:%S GMT")
        m.update(state="shutting-down", ends=now() + 60 * st["off_minutes"], reason=reason, transition=f"User initiated ({date})" if reason != "Client.InstanceInitiatedShutdown" else "")


def settle(st):
    """What has happened by itself since the last call."""
    for i, m in list(st["machines"].items()):
        if m["state"] == "shutting-down" and now() >= m["ends"]:
            m["state"] = "terminated"
            st["volumes"].pop("vol-" + i, None)
        if m["state"] == "terminated" and now() >= m.get("ends", 1e12) + 3600:
            del st["machines"][i]


def TerminateInstances(st, p):
    for i in p["InstanceIds"]:
        need(i in st["machines"], "InvalidInstanceID.NotFound")
        if not st.get("immortal"):
            off(st, i, "Client.UserInitiatedShutdown")
    return {"TerminatingInstances": [{"InstanceId": i, "CurrentState": {"Name": "shutting-down", "Code": 32}} for i in p["InstanceIds"]]}


def GetConsoleOutput(st, p):
    need(p["InstanceId"] in st["machines"], "InvalidInstanceID.NotFound")
    try:
        text = open(os.path.join(HOME, "console"), "rb").read()[-65536:].decode("latin-1")
    except FileNotFoundError:
        text = ""
    if st["truncate"]:
        text = "".join(text.splitlines(True)[st["truncate"]:])
    return {"InstanceId": p["InstanceId"], "Timestamp": stamp(), **({"Output": base64.b64encode(text.replace("\n", "\r\n").encode("latin-1")).decode()} if text else {})}      # the CLI decodes it


def DescribeVolumes(st, p):
    return {"Volumes": [{"VolumeId": v} for v, x in st["volumes"].items() if matches(x, p.get("Filters"), {})]}


# ---------------------------------------------------------------- CloudWatch
def PutMetricAlarm(st, p):
    need(not st.get("alarm_refused"), "AccessDenied")
    need(p["Period"] * p["EvaluationPeriods"] <= 86400, "ValidationError", "Metrics cannot be checked across more than a day")
    need(p["AlarmActions"] == [ACTION] and st["service_role"], "ValidationError")
    st["alarms"][p["AlarmName"]] = {**p, "ActionsEnabled": True, "StateValue": "OK", **st.get("alarm_patch", {})}
    return {}


def DescribeAlarms(st, p):
    return {"MetricAlarms": [a for n, a in st["alarms"].items() if n in p.get("AlarmNames", [n]) and n.startswith(p.get("AlarmNamePrefix", ""))], "CompositeAlarms": []}


def DeleteAlarms(st, p):
    for a in p["AlarmNames"]:
        m = st["alarms"].get(a) and st["machines"].get(st["alarms"][a]["Dimensions"][0]["Value"])
        need(not m or m["state"] == "terminated", "TestFailed", "the alarm of a machine that is on")
        st["alarms"].pop(a, None)
    return {}


def GetMetricStatistics(st, p):
    m = st["machines"][p["Dimensions"][0]["Value"]]
    need(p["Period"] == 300 and p["Statistics"] == ["Maximum"], "InvalidParameterValue")
    n = int((now() - m["launch"]) // 300) if st["points"] is None else st["points"]
    return {"Label": "CPUUtilization", "Datapoints": [{"Timestamp": stamp(m["launch"] + 300 * k), "Maximum": 5.0, "Unit": "Percent"} for k in range(n)]}


def note(st, name, kind, summary, data):
    st["history"].append({"AlarmName": name, "AlarmType": "MetricAlarm", "Timestamp": stamp(), "HistoryItemType": kind, "HistorySummary": summary, "HistoryData": json.dumps(data)})


def SetAlarmState(st, p):
    need(p["AlarmName"] in st["alarms"], "ResourceNotFound")
    a, mode = st["alarms"][p["AlarmName"]], st["alarm_mode"]
    i = a["Dimensions"][0]["Value"]
    st["firings"] = st.get("firings", 0) + 1
    st["results_safe"] = bool(glob.glob(os.path.join(os.environ["HOME"], "fnx-short-*", "results.txt")))
    if mode == "ignored":
        return {}
    note(st, p["AlarmName"], "StateUpdate", "Alarm updated from OK to ALARM", {"version": "1.0", "oldState": {"stateValue": "OK"}, "newState": {"stateValue": "ALARM", "stateReason": p["StateReason"]}})
    if mode in ("works", "lies", "odd", "manual"):
        note(st, p["AlarmName"], "Action", f"Terminate EC2 Instance '{i}' action completed successfully", {"actionState": "Succeeded", "notificationResource": st["action_text"], "stateUpdateTimestamp": 0, "error": None})
    if mode == "fails":
        note(st, p["AlarmName"], "Action", f"Terminate EC2 Instance '{i}' failed", {"actionState": "Failed", "notificationResource": ACTION, "error": None})
    if mode in ("works", "odd", "silent"):
        off(st, i, "Client.SomethingNew" if mode == "odd" else "Client.UserInitiatedShutdown")
    if mode == "manual":                                                        # the alarm did nothing, and somebody terminates it by hand half an hour later
        off(st, i, "Client.UserInitiatedShutdown", now() + 1800)
    if mode == "self_off":                                                      # a dead alarm, and a machine that turns itself off a moment later
        off(st, i, "Client.InstanceInitiatedShutdown")
    return {}


def DescribeAlarmHistory(st, p):
    return {"AlarmHistoryItems": [h for h in reversed(st["history"]) if h["AlarmName"] == p["AlarmName"]]}


# ---------------------------------------------------------------- the call
def fake_call(self, operation, params):
    model = self.meta.service_model.operation_model(operation)
    params = self._emit_api_params(api_params=dict(params), operation_model=model, context={
        "client_region": self.meta.region_name, "client_config": self.meta.config, "has_streaming_input": model.has_streaming_input, "auth_type": None})
    self._serializer.serialize_to_request(dict(params), model)                  # the checks of the real client
    os.makedirs(HOME, exist_ok=True)
    with open(PATH + ".lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        st = {**json.loads(json.dumps(NEW)), **(json.load(open(PATH)) if os.path.exists(PATH) else {})}
        settle(st)
        n = st["calls"][operation] = st["calls"].get(operation, 0) + 1
        fail = [f.split(":") for f in os.environ.get("FAKE_FAIL", "").split(",") if f]
        fail = next((f for f in fail if (f[0] == operation and f[1] in (str(n), "*")) or (f[0] == "*" and f[1] == str(len(st["log"]) + 1))), None)
        st["log"].append(operation)
        error, answer = None, None
        if fail:
            st["fired"] = st.get("fired", 0) + 1
        try:
            if fail and fail[3:] != ["after"]:
                raise Refused(fail[2], "the test wants an error here")
            check_values(model.input_shape, {k: v for k, v in params.items() if k != "Body"}, operation) if model.input_shape else None
            if operation not in globals():
                raise Refused("TestFailed", f"the fake does not know {operation}")
            answer = globals()[operation](st, params)
            if fail:
                raise Refused(fail[2], "the test loses the answer here")
        except Refused as e:
            error = e
        json.dump(st, open(PATH + ".new", "w"), indent=1)
        os.replace(PATH + ".new", PATH)
    if os.environ.get("FAKE_KILL") in (str(len(st["log"])), operation):
        os.killpg(int(os.environ.get("FAKE_GROUP") or os.getpgid(0)), signal.SIGKILL)
    if error:
        raise self.exceptions.from_code(error.code)({"Error": {"Code": error.code, "Message": error.message}, "ResponseMetadata": {"HTTPStatusCode": 400}}, operation)
    answer = {**answer, "ResponseMetadata": {"HTTPStatusCode": 200}}
    self.meta.events.emit(f"after-call.{self.meta.service_model.service_id.hyphenize()}.{operation}", http_response=None, parsed=answer, model=model, context={})
    return answer                                                              # the event is what makes `s3api get-object` write its file


def serve(path):
    """The same command, faster: one process has already read the CLI and its models, and every command is a copy (fork) of it. See bin/aws_client.py."""
    global HOME, PATH
    files, load = {}, loaders.JSONFileLoader.load_file
    loaders.JSONFileLoader.load_file = lambda self, f: files[f] if f in files else files.setdefault(f, load(self, f))
    ear = socket.socket(socket.AF_UNIX)
    ear.bind(path)
    ear.listen(64)
    signal.signal(signal.SIGCHLD, signal.SIG_IGN)
    for service in ("ec2", "cloudwatch", "iam"):                                # in the parent: the copies find everything read
        clidriver.create_clidriver().session.create_client(service, region_name="us-east-1")
    while True:
        call, _ = ear.accept()
        if os.fork():
            call.close()
            continue
        ear.close()
        signal.signal(signal.SIGCHLD, signal.SIG_DFL)
        head, fds, _, _ = socket.recv_fds(call, 8, 3)
        with call.makefile("rb") as f:
            args, env, folder = json.loads(f.read(int.from_bytes(head, "big")))
        for k, fd in enumerate(fds):
            os.dup2(fd, k)
            os.close(fd)
        data = os.environ["AWS_DATA_PATH"]                                      # set by awscli when it is imported
        os.environ.clear()
        os.environ.update({**env, "AWS_DATA_PATH": data})
        os.chdir(folder)
        HOME, PATH, sys.argv = env["FAKE_AWS"], os.path.join(env["FAKE_AWS"], "state.json"), ["aws", *args]
        try:
            rc = clidriver.main() or 0
        except SystemExit as e:
            rc = e.code or 0
        try:
            sys.stdout.flush()
            sys.stderr.flush()
            call.sendall(bytes([rc]))
        except BrokenPipeError:                                                 # the page was closed
            pass
        os._exit(0)


client.BaseClient._make_api_call = fake_call


def nap(seconds):
    """The waiters of the CLI: the clock moves instead, as in bin/sleep."""
    with open(PATH + ".lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        t = now() - time.time() + seconds
        with open(os.path.join(HOME, "clock.new"), "w") as f:
            f.write(str(int(t)))
        os.replace(os.path.join(HOME, "clock.new"), os.path.join(HOME, "clock"))


time.sleep = nap
if sys.argv[1:2] == ["--serve"]:
    serve(sys.argv[2])
sys.exit(clidriver.main())
