#!/usr/bin/env python3
"""Reads what AWS says about the alarm that must terminate the machine (docs/rtl-fpga/f2-short-run/PIANO.md, section 3). Runs in CloudShell (Python 3.9).
  judge.py ready   <describe-alarms> <get-metric-statistics> <describe-alarm-history> <machine> <minutes of the cap>
      0: it can be fired.  1: not yet, says why.  2: never, says why.
  judge.py verdict <describe-alarm-history> <describe-instances> <code> <epoch of the firing> <minutes> [--last]
      0: prints the verdict (one line).  1: too early.  3: the machine is on and the history does not have our code: it was never fired.
      4: no verdict can be given yet: an answer of AWS is missing, or the machine is still shutting down.
--last: the time is over. The files are the JSON answers of the AWS CLI; an empty one is an answer that did not come."""
import datetime
import json
import re
import sys

ACTION = 'arn:aws:automate:us-east-1:ec2:terminate'


def load(name):
    try:
        return json.load(open(name))
    except (OSError, ValueError):
        return None


def seconds(text):
    if isinstance(text, (int, float)):
        return float(text)
    m = re.match(r'(\d{4}-\d\d-\d\dT\d\d:\d\d:\d\d)(\.\d+)?(Z|[+-]\d\d:?\d\d)?$', text)
    t = datetime.datetime.strptime(m[1] + (m[3] or 'Z').replace('Z', '+0000').replace(':', ''), '%Y-%m-%dT%H:%M:%S%z') if m else None
    return t.timestamp() + float(m[2] or 0) if t else 0.0


def actions(history):
    """[(time, Succeeded | Failed | the raw text)] of the actions that terminate, the oldest first."""
    out = []
    for i in history.get('AlarmHistoryItems', []):
        if i.get('HistoryItemType') != 'Action':
            continue
        try:
            data = json.loads(i.get('HistoryData') or '{}')
        except ValueError:
            data = {}
        state = data.get('actionState')
        known = state in ('Succeeded', 'Failed') and any(x in json.dumps(data) for x in (ACTION, 'AWS_EC2.InstanceId.Terminate'))      # the second: seen on re:Post, for Stop
        out.append((seconds(i['Timestamp']), state if known else i.get('HistorySummary', '?')))
    return sorted(out)


def ready(alarms, stats, history, machine, minutes):
    alarms, stats, history = load(alarms), load(stats), load(history)
    if None in (alarms, stats, history):
        return 1, 'AWS non ha risposto'
    found = alarms.get('MetricAlarms', [])
    if len(found) != 1:
        return 1, "l'allarme non c'è ancora"
    a = found[0]
    want = {'ActionsEnabled': True, 'AlarmActions': [ACTION], 'Namespace': 'AWS/EC2', 'MetricName': 'CPUUtilization', 'Threshold': 0.0,
            'ComparisonOperator': 'GreaterThanOrEqualToThreshold', 'TreatMissingData': 'notBreaching', 'Period': 300,
            'EvaluationPeriods': int(minutes) // 5, 'DatapointsToAlarm': int(minutes) // 5, 'Dimensions': [{'Name': 'InstanceId', 'Value': machine}]}
    wrong = [f'{k}={a.get(k)}' for k, v in want.items() if a.get(k) != v]
    if wrong:
        return 2, "l'allarme non è quello giusto: " + ', '.join(wrong)
    if actions(history) or a.get('StateValue') == 'ALARM':
        return 2, "l'allarme è già scattato prima della prova"
    if a.get('StateValue') != 'OK':
        return 1, f"l'allarme non è ancora in stato OK ({a.get('StateValue')})"
    points = len(stats.get('Datapoints', []))
    if not points:
        return 1, 'AWS non ha ancora nessuna misura di questa macchina'
    return 0, f"allarme OK, con {points} misure vere di questa macchina"


def verdict(history, instances, code, fired, minutes, last):
    h = load(history)
    try:
        i = load(instances)['Reservations'][0]['Instances'][0]
        state = i['State']['Name']
    except (KeyError, IndexError, TypeError):
        return 4, 'AWS non ha detto in che stato è la macchina'
    if h is None:
        return 4, "AWS non ha dato la storia dell'allarme"
    why = i.get('StateReason', {}).get('Code', 'nessun motivo')
    m = re.search(r'\((\d{4}-\d\d-\d\d) (\d\d:\d\d:\d\d) GMT\)', i.get('StateTransitionReason', ''))
    off = seconds(f'{m[1]}T{m[2]}Z') - float(fired) if m else None               # seconds from the firing to the termination
    in_time = off is not None and -60 <= off <= int(minutes) * 60
    ours = [seconds(x['Timestamp']) for x in h.get('AlarmHistoryItems', []) if x.get('HistoryItemType') == 'StateUpdate' and code in (x.get('HistoryData') or '') + x.get('HistorySummary', '')]
    after = [s for t, s in actions(h) if t >= (min(ours) if ours else float(fired)) - 1]
    if not ours and not after and state == 'running':
        return 3, 'lo scatto non compare nella storia'
    if not ours and not after:                                                  # the page closed just before the firing, and the machine went off by itself
        return (0, 'NON FATTA: lo scatto non compare nella storia, e la macchina non è più accesa') if last else (1, f'lo scatto non compare nella storia, macchina: {state}')
    if state == 'terminated' and why == 'Client.InstanceInitiatedShutdown':
        return 0, 'NON RIUSCITA: la macchina si è spenta da sola, non per l\'allarme'
    if 'Succeeded' in after and state == 'terminated':
        if ours and why == 'Client.UserInitiatedShutdown' and in_time:
            return 0, f'RIUSCITA: l\'allarme ha terminato la macchina in {max(0, off):.0f} secondi ({why})'
        return 0, (f'DA LEGGERE: azione riuscita e macchina terminata; motivo "{why}", ' + (f'{off / 60:.0f} minuti dopo lo scatto' if off is not None else 'ora non scritta da AWS')
                   + ('' if ours else ', il nostro codice non è nella storia'))
    if 'Failed' in after and 'Succeeded' not in after:
        return 0, 'NON RIUSCITA: AWS dice che l\'azione dell\'allarme è fallita'
    if last and state == 'shutting-down':                                       # it can take more than ten minutes, and costs nothing: no verdict before the end
        return 4, 'la macchina si sta ancora spegnendo'
    if not last:
        return 1, f'azione: {after[-1] if after else "non ancora"}, macchina: {state}'
    if 'Succeeded' in after:
        return 0, f'NON RIUSCITA: AWS dice che l\'azione è riuscita, ma la macchina è {state}'
    if state == 'terminated':
        return 0, f'DA LEGGERE: macchina terminata ({why}), ma ' + (f'l\'azione è scritta in un modo che non conosco: {after[-1]}' if after else 'nella storia non c\'è nessuna azione')
    return 0, f'NON RIUSCITA: l\'allarme è scattato, azione: {after[-1] if after else "nessuna"}, macchina: {state}'


if __name__ == '__main__':
    args = [a for a in sys.argv[1:] if a != '--last']
    if args[:1] == ['ready'] and len(args) == 6:
        rc, text = ready(*args[1:])
    elif args[:1] == ['verdict'] and len(args) == 6:
        rc, text = verdict(*args[1:], '--last' in sys.argv)
    else:
        sys.exit(__doc__)
    print(' '.join(text.split()))
    sys.exit(rc)
