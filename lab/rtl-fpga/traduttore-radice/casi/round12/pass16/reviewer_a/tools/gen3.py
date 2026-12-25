import sys
n=int(sys.argv[1]); w=int(sys.argv[2]); k=sys.argv[3]
print(f"module t(input clk, input [63:0] a, output logic [7:0] o, output logic [{w-1}:0] z);")
print(f" logic [{w-1}:0] s = 5; always_ff @(posedge clk) s <= s + a[{w-1}:0];")
print(f" wire [{w-1}:0] w0 = s;")
for i in range(1,n): print(f" wire [{w-1}:0] w{i} = w{i-1} ^ {{a[{i%64}], w{i-1}[{w-1}:1]}};")
print(f" assign z = w{n-1};")
print({"chg":f" always @(w{n-1}) o <= o + 1;","iff":f" always @(posedge clk or w{n-1}) o <= o + 1;","neg":f" always @(negedge w{n-1}[2]) o <= o + 1;"}[k]+"\nendmodule")
