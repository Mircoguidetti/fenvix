import sys
n=int(sys.argv[1]); name=sys.argv[2]; den=sys.argv[3]
print(f"""module {name}(input clk, input signed [31:0] xi, yi, zi, output logic signed [31:0] o);
 wire signed [31:0] x0 = xi, y0 = yi, z0 = zi;""")
for i in range(n): print(f" wire signed [31:0] x{i+1}, y{i+1}, z{i+1}; stage #({i}, 32'd{(0x3243F6A8>>i)}) s{i}(x{i}, y{i}, z{i}, x{i+1}, y{i+1}, z{i+1});")
print(f""" wire signed [31:0] q; gain g(x{n}, {den}, q);
 always_ff @(posedge clk) o <= q;
endmodule
module stage #(parameter int I = 0, parameter signed [31:0] T = 0)(input signed [31:0] x, y, z, output signed [31:0] xo, yo, zo);
 assign xo = z[31] ? x + (y >>> I) : x - (y >>> I);
 assign yo = z[31] ? y - (x >>> I) : y + (x >>> I);
 assign zo = z[31] ? z + T : z - T;
endmodule
module gain(input signed [31:0] num, den, output signed [31:0] q);
 assign q = num / den;
endmodule""")
