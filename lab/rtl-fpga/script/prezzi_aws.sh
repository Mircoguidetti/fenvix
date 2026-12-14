#!/bin/sh
# Rilegge i prezzi on-demand dal listino pubblico AWS (stesso file usato dalla calcolatrice AWS).
for r in "US%20East%20(N.%20Virginia)" "EU%20(Frankfurt)"; do
  curl -s --compressed "https://b0.p.awsstatic.com/pricing/2.0/meteredUnitMaps/ec2/USD/current/ec2-ondemand-without-sec-sel/$r/Linux/index.json" |
  python3 -I -c "
import json,sys;d=json.load(sys.stdin)
for k,v in d['regions'].items():
  for x in v.values():
    if x.get('Instance Type') in ('f2.6xlarge','f2.12xlarge','f2.48xlarge','c7i.4xlarge'): print(k,x['Instance Type'],x['price'])"
done
