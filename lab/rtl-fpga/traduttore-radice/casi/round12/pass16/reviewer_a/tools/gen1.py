import sys
n=int(sys.argv[1]); kind=sys.argv[2]
L=["module t(input clk, input signed [31:0] a, b, c, output logic signed [31:0] o, p);"]
L.append(" wire signed [31:0] x0 = a, y0 = b;")
for i in range(n):
    if kind in("cordic","cse"): L.append(f" wire signed [31:0] x{i+1} = y{i}[31] ? x{i} - (y{i} >>> {i%16}) : x{i} + (y{i} >>> {i%16}); wire signed [31:0] y{i+1} = y{i}[31] ? y{i} + (x{i} >>> {i%16}) : y{i} - (x{i} >>> {i%16});")
if kind=="cordic": L.append(f" wire signed [31:0] gain = 1; wire signed [31:0] r = x{n} / gain; always_ff @(posedge clk) begin o <= r; p <= y{n}; end")
if kind=="cse": L.append(f" always_ff @(posedge clk) o <= x{n} / c;\n always_ff @(posedge clk) p <= x{n} / c + 1;")
L.append("endmodule"); print("\n".join(L))
