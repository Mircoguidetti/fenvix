"""A fake AWS behind the real AWS CLI: the `aws` command of the tests (tests/bin/aws runs this file with the Python of a venv with awscli==1.46.3).

The CLI parses the arguments, checks them against the API model, follows its waiters and paginators and prints the answers; only the call over the
network is replaced (BaseClient._make_api_call). The fake keeps the state in $FAKE_AWS/state.json and also checks what the CLI lets through:
enumerations, IAM policies, the limits of an alarm, the client token of an image, who is calling. An operation it does not know is an error.

Environment: FAKE_AWS=<folder>; FAKE_AS=machine: the caller is a machine with the profile of the role, with only the permissions of its policy.
FAKE_FAIL="<Operation>:<n>:<Code>[:after]": the n-th call of that operation in the state's life fails ("after": the work is done, the answer lost)."""
import base64
import datetime
import fcntl
import fnmatch
import hashlib
import io
import json
import os
import re
import sys
import tarfile
import time

from awscli.clidriver import main                                              # first: it puts its own botocore on the path
import botocore.client as client
from botocore.response import StreamingBody

HOME = os.environ["FAKE_AWS"]
PATH = os.path.join(HOME, "state.json")
ACCOUNT = "111122223333"
NEW = {"buckets": {}, "roles": {}, "profiles": {}, "machines": {}, "volumes": {}, "alarms": {}, "images": {}, "calls": {}, "log": [], "serial": 0,
       "zones": {"us-east-1a": "no room", "us-east-1b": "room"}, "image_polls": 2, "image_result": "available", "service_role": False}


class Refused(Exception):
    def __init__(self, code, message=""):
        self.code, self.message = code, message or code


def need(condition, code, message=""):
    if not condition:
        raise Refused(code, message)


def blob(bucket, key):
    return os.path.join(HOME, "objects", hashlib.sha256(f"{bucket}/{key}".encode()).hexdigest())


def stamp(seconds=None):
    """The CLI hands dates on as the text of the answer."""
    return datetime.datetime.fromtimestamp(seconds or time.time(), datetime.timezone.utc).strftime("%Y-%m-%dT%H:%M:%S+00:00")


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


def policy(text, trust=False):
    p = json.loads(text)
    need(p.get("Version") == "2012-10-17" and p["Statement"], "MalformedPolicyDocument")
    for s in p["Statement"]:
        need(s["Effect"] in ("Allow", "Deny") and s["Action"] and set(s) <= {"Effect", "Action", "Resource", "Principal", "Sid"}, "MalformedPolicyDocument")
        need(("Principal" in s) == trust and ("Resource" in s) != trust, "MalformedPolicyDocument")
        for r in s.get("Resource", []):
            need(re.fullmatch(r"arn:aws:s3:::[a-z0-9-]+/[a-z]+/\*", r), "MalformedPolicyDocument", r)
    return p


def allowed(st, operation, p):
    """A machine: only what the policy of its role allows."""
    for role in st["roles"].values():
        for doc in role["policies"].values():
            for s in doc["Statement"]:
                actions = [s["Action"]] if isinstance(s["Action"], str) else s["Action"]
                if any(fnmatch.fnmatchcase(f"s3:{operation}", a) for a in actions) and any(f"arn:aws:s3:::{p.get('Bucket')}/{p.get('Key')}".startswith(r[:-1]) for r in s["Resource"]):
                    return True
    return False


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


# ---------------------------------------------------------------- S3
def bucket(st, p):
    need(p["Bucket"] in st["buckets"], "NoSuchBucket")
    return st["buckets"][p["Bucket"]]


def ListBuckets(st, p):
    ghosts = st.get("ghosts", [])                                               # just deleted, and still in the list for a few times
    st["ghosts"] = [[b, n - 1] for b, n in ghosts if n > 1]
    return {"Buckets": [{"Name": b, "CreationDate": stamp()} for b in sorted([*st["buckets"], *(b for b, _ in ghosts)])]}


def CreateBucket(st, p):
    need(re.fullmatch(r"[a-z0-9][a-z0-9-]{1,61}[a-z0-9]", p["Bucket"]), "InvalidBucketName")
    st["buckets"].setdefault(p["Bucket"], {"objects": {}, "private": False, "tags": {}, "rules": []})
    return {"Location": "/" + p["Bucket"]}


def PutPublicAccessBlock(st, p):
    bucket(st, p)["private"] = all(p["PublicAccessBlockConfiguration"].get(k) for k in
                                   ("BlockPublicAcls", "IgnorePublicAcls", "BlockPublicPolicy", "RestrictPublicBuckets"))
    return {}


def PutBucketTagging(st, p):
    bucket(st, p)["tags"] = {t["Key"]: t["Value"] for t in p["Tagging"]["TagSet"]}
    return {}


def GetBucketTagging(st, p):
    need(bucket(st, p).get("tags"), "NoSuchTagSet", "The TagSet does not exist")
    return {"TagSet": [{"Key": k, "Value": v} for k, v in bucket(st, p)["tags"].items()]}


def PutBucketLifecycleConfiguration(st, p):
    rules = p["LifecycleConfiguration"]["Rules"]
    for r in rules:
        need(r["Status"] == "Enabled" and "Filter" in r and r["Expiration"]["Days"] > 0, "MalformedXML")
    bucket(st, p)["rules"] = [[r["Filter"].get("Prefix", ""), r["Expiration"]["Days"]] for r in rules]
    return {}


def PutObject(st, p):
    b, body = bucket(st, p), p.get("Body", b"")
    data = body if isinstance(body, bytes) else body.read()
    digest = hashlib.sha256(data).digest()
    if "ChecksumSHA256" in p:
        need(base64.b64decode(p["ChecksumSHA256"]) == digest, "BadDigest", "The SHA256 you specified did not match the calculated checksum.")
    os.makedirs(os.path.join(HOME, "objects"), exist_ok=True)
    with open(blob(p["Bucket"], p["Key"]), "wb") as f:
        f.write(data)
    b["objects"][p["Key"]] = {"size": len(data), "checked": "ChecksumSHA256" in p}
    return {"ETag": '"%s"' % hashlib.md5(data).hexdigest()}


def head(st, p, code):
    need(p["Key"] in bucket(st, p)["objects"], code)
    return {"ContentLength": bucket(st, p)["objects"][p["Key"]]["size"], "ETag": '"0"', "LastModified": stamp()}


def HeadObject(st, p):
    return head(st, p, "404")


def GetObject(st, p):
    answer = head(st, p, "NoSuchKey")
    data = open(blob(p["Bucket"], p["Key"]), "rb").read()
    if st.get("corrupt") and p["Key"].endswith(st["corrupt"]):
        data = data[:-1] + bytes([data[-1] ^ 1])
    return {**answer, "Body": StreamingBody(io.BytesIO(data), len(data))}


def ListObjectsV2(st, p):
    found = [k for k in sorted(bucket(st, p)["objects"]) if k.startswith(p.get("Prefix", ""))][:p.get("MaxKeys", 1000)]
    return {"KeyCount": len(found), "IsTruncated": False, "Name": p["Bucket"],
            **({"Contents": [{"Key": k, "Size": st["buckets"][p["Bucket"]]["objects"][k]["size"], "LastModified": stamp(), "ETag": '"0"'} for k in found]} if found else {})}


def DeleteObject(st, p):
    bucket(st, p)["objects"].pop(p["Key"], None)
    return {}


def DeleteBucket(st, p):
    need(not bucket(st, p)["objects"], "BucketNotEmpty")
    del st["buckets"][p["Bucket"]]
    st["ghosts"] = [[p["Bucket"], st.get("ghost_lists", 0)]] if st.get("ghost_lists") else []
    return {}


# ---------------------------------------------------------------- IAM
def role(st, name):
    need(name in st["roles"], "NoSuchEntity", f"The role with name {name} cannot be found.")
    return st["roles"][name]


def role_answer(name, t):
    return {"RoleName": name, "Path": "/", "RoleId": "AROA0000000000000000", "Arn": f"arn:aws:iam::{ACCOUNT}:role/{name}", "CreateDate": stamp(),
            "Tags": [{"Key": k, "Value": v} for k, v in t.items()]}


def GetRole(st, p):
    if p["RoleName"] == "AWSServiceRoleForCloudWatchEvents" and st["service_role"]:
        return {"Role": role_answer(p["RoleName"], {})}
    return {"Role": role_answer(p["RoleName"], role(st, p["RoleName"])["tags"])}


def CreateRole(st, p):
    need(p["RoleName"] not in st["roles"], "EntityAlreadyExists")
    doc = policy(p["AssumeRolePolicyDocument"], trust=True)
    need(doc["Statement"][0]["Principal"] == {"Service": "ec2.amazonaws.com"} and doc["Statement"][0]["Action"] == "sts:AssumeRole", "MalformedPolicyDocument")
    st["roles"][p["RoleName"]] = {"tags": tags(p), "policies": {}}
    return {"Role": role_answer(p["RoleName"], tags(p))}


def CreateServiceLinkedRole(st, p):
    need(p["AWSServiceName"] == "events.amazonaws.com", "InvalidInput")
    need(not st["service_role"], "InvalidInput", "Service role name AWSServiceRoleForCloudWatchEvents has been taken in this account")
    st["service_role"] = True
    return {"Role": role_answer("AWSServiceRoleForCloudWatchEvents", {})}


def PutRolePolicy(st, p):
    role(st, p["RoleName"])["policies"][p["PolicyName"]] = policy(p["PolicyDocument"])
    return {}


def DeleteRolePolicy(st, p):
    need(p["PolicyName"] in role(st, p["RoleName"])["policies"], "NoSuchEntity")
    del st["roles"][p["RoleName"]]["policies"][p["PolicyName"]]
    return {}


def DeleteRole(st, p):
    need(not role(st, p["RoleName"])["policies"] and not any(p["RoleName"] in r["roles"] for r in st["profiles"].values()), "DeleteConflict")
    del st["roles"][p["RoleName"]]
    return {}


def profile(st, p):
    need(p["InstanceProfileName"] in st["profiles"], "NoSuchEntity", "Instance Profile cannot be found.")
    return st["profiles"][p["InstanceProfileName"]]["roles"]


def GetInstanceProfile(st, p):
    name = p["InstanceProfileName"]
    return {"InstanceProfile": {"InstanceProfileName": name, "Path": "/", "InstanceProfileId": "AIPA0000000000000000", "CreateDate": stamp(),
                                "Arn": f"arn:aws:iam::{ACCOUNT}:instance-profile/{name}", "Roles": [role_answer(r, {}) for r in profile(st, p)],
                                "Tags": [{"Key": k, "Value": v} for k, v in st["profiles"][name]["tags"].items()]}}


def CreateInstanceProfile(st, p):
    need(p["InstanceProfileName"] not in st["profiles"], "EntityAlreadyExists")
    st["profiles"][p["InstanceProfileName"]] = {"roles": [], "tags": tags(p)}
    return GetInstanceProfile(st, p)


def AddRoleToInstanceProfile(st, p):
    role(st, p["RoleName"])
    need(not profile(st, p), "LimitExceeded")
    profile(st, p).append(p["RoleName"])
    return {}


def RemoveRoleFromInstanceProfile(st, p):
    need(p["RoleName"] in profile(st, p), "NoSuchEntity")
    profile(st, p).remove(p["RoleName"])
    return {}


def DeleteInstanceProfile(st, p):
    need(not profile(st, p), "DeleteConflict")
    del st["profiles"][p["InstanceProfileName"]]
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
    name = p["IamInstanceProfile"]["Name"]
    need(st["profiles"].get(name, {}).get("roles"), "InvalidParameterValue", f"Value ({name}) for parameter iamInstanceProfile.name is invalid. Invalid IAM Instance Profile name")
    need(p["InstanceInitiatedShutdownBehavior"] == "terminate", "TestFailed", "the machine would stay after a shutdown")
    disk = p["BlockDeviceMappings"][0]
    need(disk["DeviceName"] == "/dev/sda1" and disk["Ebs"]["DeleteOnTermination"] and disk["Ebs"]["VolumeSize"] >= 120, "InvalidBlockDeviceMapping")
    need(len(base64.b64decode(p["UserData"])) <= 16384 if isinstance(p["UserData"], str) else len(p["UserData"]) <= 16384, "InvalidUserData.Malformed")
    need(len(p["ClientToken"]) <= 64, "InvalidParameterValue")
    need(not p.get("DryRun"), "DryRunOperation", "Request would have succeeded, but DryRun flag is set.")
    for i, m in st["machines"].items():
        if m["token"] == p["ClientToken"]:
            return {"Instances": [{"InstanceId": i}]}
    need(st["zones"][p["SubnetId"][7:]] == "room", "InsufficientInstanceCapacity")
    st["serial"] += 1
    i = "i-%017x" % st["serial"]
    data = p["UserData"]
    with open(os.path.join(HOME, "user-data.sh"), "wb") as f:
        try:
            f.write(base64.b64decode(data, validate=True))
        except ValueError:
            f.write(data.encode() if isinstance(data, str) else data)
    st["machines"][i] = {"state": "running", "launch": time.time(), "tags": tags(p, "instance"), "profile": name, "token": p["ClientToken"], "id": i, "hidden": st.get("blind", 0)}
    st["volumes"]["vol-" + i] = {"tags": tags(p, "volume"), "machine": i}
    return {"Instances": [{"InstanceId": i}]}


def DescribeInstances(st, p):
    for i in p.get("InstanceIds", []):
        need(i in st["machines"], "InvalidInstanceID.NotFound")
    found = [m for i, m in st["machines"].items() if i in p.get("InstanceIds", [i]) and matches(m, p.get("Filters"), {"instance-state-name": "state"}) and m.get("hidden", 0) <= 0]
    for m in st["machines"].values():                                           # "blind": a new machine is not in the first answers (eventual consistency)
        m["hidden"] = m.get("hidden", 0) - 1
    return {"Reservations": [{"Instances": [{
        "InstanceId": m["id"], "State": {"Name": m["state"], "Code": 16}, "LaunchTime": stamp(m["launch"]),
        "Tags": [{"Key": k, "Value": v} for k, v in m["tags"].items()], "InstanceType": "f2.6xlarge",
        **({"IamInstanceProfile": {"Arn": f"arn:aws:iam::{ACCOUNT}:instance-profile/{m['profile']}"}} if m["profile"] else {})}]} for m in found]}


def TerminateInstances(st, p):
    for i in p["InstanceIds"]:
        need(i in st["machines"], "InvalidInstanceID.NotFound")
        if not st.get("immortal"):
            st["machines"][i]["state"] = "terminated"
            st["volumes"].pop("vol-" + i, None)
    return {"TerminatingInstances": [{"InstanceId": i, "CurrentState": {"Name": "shutting-down", "Code": 32}} for i in p["InstanceIds"]]}


def GetConsoleOutput(st, p):
    need(p["InstanceId"] in st["machines"], "InvalidInstanceID.NotFound")
    try:
        text = open(os.path.join(HOME, "console"), "rb").read()[-65536:]
    except FileNotFoundError:
        text = b""
    return {"InstanceId": p["InstanceId"], "Timestamp": stamp(), **({"Output": text.decode("latin-1")} if text else {})}


def DescribeVolumes(st, p):
    return {"Volumes": [{"VolumeId": v} for v, x in st["volumes"].items() if matches(x, p.get("Filters"), {})]}


def CreateFpgaImage(st, p):
    where = p["InputStorageLocation"]
    need(where["Key"] in bucket(st, where)["objects"], "InvalidParameterValue", "the design checkpoint does not exist")
    bucket(st, p["LogsStorageLocation"])
    need(len(p["ClientToken"]) <= 64 and len(p["Name"]) <= 128 and len(p["Description"]) <= 255, "InvalidParameterValue")
    asked = json.dumps({k: v for k, v in p.items()}, sort_keys=True)
    for i in st["images"].values():
        if i["token"] == p["ClientToken"]:
            need(i["asked"] == asked, "IdempotentParameterMismatch")
            return {"FpgaImageId": i["id"], "FpgaImageGlobalId": i["global"]}
    old = st.setdefault("deleted_images", {}).get(p["ClientToken"])             # the worst case: the token goes on giving back an image that is gone
    if old:
        return {"FpgaImageId": old, "FpgaImageGlobalId": "a" + old.replace("afi", "gfi")}
    with tarfile.open(blob(where["Bucket"], where["Key"])) as t:                # what the AFI guide wants in the package
        names = [n.removeprefix("./") for n in t.getnames()]
        need(any(re.fullmatch(r"to_aws/.*\.manifest\.txt", n) for n in names) and any(re.fullmatch(r"to_aws/.*\.dcp", n) for n in names), "InvalidParameterValue")
    st["serial"] += 1
    i = {"id": "afi-%017x" % st["serial"], "global": "agfi-%017x" % st["serial"], "token": p["ClientToken"], "asked": asked, "tags": tags(p, "fpga-image"),
         "polls": st["image_polls"], "state": "pending", "result": st["image_result"], "logs": p["LogsStorageLocation"], "name": p["Name"]}
    st["images"][i["id"]] = i
    return {"FpgaImageId": i["id"], "FpgaImageGlobalId": i["global"]}


def DescribeFpgaImages(st, p):
    for i in p.get("FpgaImageIds", []):
        need(i in st["images"], "InvalidFpgaImageID.NotFound")
    if "FpgaImageIds" in p:                                                     # time goes by when somebody waits for one image
        for i in p["FpgaImageIds"]:
            im = st["images"][i]
            if im["state"] == "pending":
                im["polls"] -= 1
                if im["polls"] <= 0:
                    im["state"] = im["result"]
                    if im["result"] == "failed":
                        PutObject(st, {"Bucket": im["logs"]["Bucket"], "Key": f"{im['logs']['Key']}{i}/State", "Body": b"UNKNOWN_BITSTREAM_GENERATE_ERROR"})
    found = [m for i, m in st["images"].items() if i in p.get("FpgaImageIds", [i]) and matches(m, p.get("Filters"), {"state": "state"})]
    return {"FpgaImages": [{"FpgaImageId": m["id"], "FpgaImageGlobalId": m["global"], "Name": m["name"], "CreateTime": stamp(),
                            "State": {"Code": m["state"], **({"Message": "UNKNOWN_BITSTREAM_GENERATE_ERROR"} if m["state"] == "failed" else {})},
                            "Tags": [{"Key": k, "Value": v} for k, v in m["tags"].items()]} for m in found]}


def DeleteFpgaImage(st, p):
    need(p["FpgaImageId"] in st["images"], "InvalidFpgaImageID.NotFound")
    st.setdefault("deleted_images", {})[st["images"].pop(p["FpgaImageId"])["token"]] = p["FpgaImageId"]
    return {"Return": True}


# ---------------------------------------------------------------- CloudWatch
def PutMetricAlarm(st, p):
    length = p["Period"] * p["EvaluationPeriods"]
    need(p["Period"] in (10, 20, 30) or p["Period"] % 60 == 0, "ValidationError")
    need(length <= (86400 if p["Period"] < 3600 else 604800), "ValidationError", "Metrics cannot be checked across more than a day")
    need(p["DatapointsToAlarm"] <= p["EvaluationPeriods"], "ValidationError")
    need(p["AlarmActions"] == ["arn:aws:automate:us-east-1:ec2:terminate"] and st["service_role"], "ValidationError")
    machine = p["Dimensions"][0]
    need(machine["Name"] == "InstanceId" and p["Namespace"] == "AWS/EC2" and p["MetricName"] == "CPUUtilization", "ValidationError")
    need(p["TreatMissingData"] == "notBreaching" and p["Threshold"] == 0 and p["ComparisonOperator"] == "GreaterThanOrEqualToThreshold", "TestFailed")
    if st.get("alarm_vanishes"):                                                # accepted, and not there afterwards
        return {}
    st["alarms"][p["AlarmName"]] = {"machine": machine["Value"], "minutes": length // 60}
    return {}


def DescribeAlarms(st, p):
    return {"MetricAlarms": [{"AlarmName": a} for a in st["alarms"] if a in p.get("AlarmNames", [a]) and a.startswith(p.get("AlarmNamePrefix", ""))], "CompositeAlarms": []}


def DeleteAlarms(st, p):
    for a in p["AlarmNames"]:
        need(a in st["alarms"] or len(p["AlarmNames"]) == 1, "ResourceNotFound")
        st["alarms"].pop(a, None)
    return {}


# ---------------------------------------------------------------- the call
def fake_call(self, operation, params):
    model = self.meta.service_model.operation_model(operation)
    params = self._emit_api_params(api_params=dict(params), operation_model=model, context={
        "client_region": self.meta.region_name, "client_config": self.meta.config, "has_streaming_input": model.has_streaming_input, "auth_type": None})
    self._serializer.serialize_to_request(dict(params), model)                  # the checks of the real client
    if hasattr(params.get("Body"), "seek"):
        params["Body"].seek(0)
    params.pop("ChecksumAlgorithm", None)
    os.makedirs(HOME, exist_ok=True)
    with open(PATH + ".lock", "w") as lock:
        fcntl.flock(lock, fcntl.LOCK_EX)
        st = {**json.loads(json.dumps(NEW)), **(json.load(open(PATH)) if os.path.exists(PATH) else {})}
        n = st["calls"][operation] = st["calls"].get(operation, 0) + 1
        fail = [f.split(":") for f in os.environ.get("FAKE_FAIL", "").split(",") if f]
        fail = next((f for f in fail if f[0] == operation and f[1] in (str(n), "*")), None)
        st["log"].append(operation)
        error, answer = None, None
        if fail:
            st["fired"] = st.get("fired", 0) + 1
        try:
            if fail and fail[3:] != ["after"]:
                raise Refused(fail[2], "the test wants an error here")
            check_values(model.input_shape, {k: v for k, v in params.items() if k != "Body"}, operation) if model.input_shape else None
            if os.environ.get("FAKE_AS") == "machine":
                need(allowed(st, operation, params), "AccessDenied", f"not authorized to perform: s3:{operation}")
            if operation not in globals():
                raise Refused("TestFailed", f"the fake does not know {operation}")
            answer = globals()[operation](st, params)
            if fail:
                raise Refused(fail[2], "the test loses the answer here")
        except Refused as e:
            error = e
        json.dump(st, open(PATH + ".new", "w"), indent=1)
        os.replace(PATH + ".new", PATH)
    if error:
        raise self.exceptions.from_code(error.code)({"Error": {"Code": error.code, "Message": error.message}, "ResponseMetadata": {"HTTPStatusCode": 400}}, operation)
    answer = {**answer, "ResponseMetadata": {"HTTPStatusCode": 200}}
    self.meta.events.emit(f"after-call.{self.meta.service_model.service_id.hyphenize()}.{operation}", http_response=None, parsed=answer, model=model, context={})
    return answer                                                              # the event is what makes `s3api get-object` write its file


client.BaseClient._make_api_call = fake_call
time.sleep = lambda seconds: None                                             # the waiters of the CLI: no time goes by here
sys.exit(main())
