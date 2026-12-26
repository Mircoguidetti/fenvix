"""Who reads the 6 wires at z of DCache.sv. Usage: python3 -I z_readers.py SRC_DIR
They only enter OptimizationBarrier modules, whose outputs are nothing but their inputs; this counts how many of the
nets on those outputs are read anywhere in DCache.sv. Zero = no value of the 6 wires can reach the rest of the chip."""
import re
import sys

src = sys.argv[1]
text = re.sub(r'//[^\n]*', '', open(f'{src}/DCache.sv').read())
wires = re.findall(r"^  wire \[40:0\] +(\w+) = 41'bz;", text, re.M)
instances = re.findall(r'^  (\w+) (\w+) \((.*?)^  \);', text, re.S | re.M)
fed, outputs, read, others = 0, 0, [], []
for w in wires:
    inside = 0
    for module, name, body in instances:
        uses = len(re.findall(rf'\b{w}\b', body))
        if not uses:
            continue
        inside += uses
        fed += 1
        inner = re.sub(r'//[^\n]*', '', open(f'{src}/{module}.sv').read())
        inner = re.search(rf'^module {module}\(.*?^\);(.*?)^endmodule', inner, re.S | re.M).group(1)
        if not re.fullmatch(r'\s*(assign io_y_\w+ = io_x_\w+;\s*)+', inner):
            sys.exit(f'{module} is not only wires')
        for net in re.findall(r'\.io_y_\w+\s*\(([^()]*)\)', body):
            net = net.strip()
            outputs += 1
            if net and len(re.findall(rf'\b{net}\b', text)) > 2:        # its declaration and this connection
                read.append(net)
    if len(re.findall(rf'\b{w}\b', text)) != inside + 1:
        others.append(w)
print(f'wires at z: {len(wires)}; they enter {fed} modules made only of wires, with {outputs} connected outputs; '
      f'outputs read: {len(read)}; wires read elsewhere: {len(others)}')
sys.exit(bool(read or others or len(wires) != 6 or fed != 6))
