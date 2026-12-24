import sys
kind, n = sys.argv[1], int(sys.argv[2]); p = print
if kind == "icg":      # porta di clock piu' una catena di fili larghi
    p(f"module icg(input clk, input en, input [63:0] a, output reg [63:0] q); reg le; always @* if (!clk) le = en; wire g = clk & le;")
    p(" wire [63:0] w0 = a ^ q;"); [p(f" wire [63:0] w{k} = {{w{k-1}[62:0], w{k-1}[63]}} ^ (w{k-1} & {{w{k-1}[7:0], w{k-1}[63:8]}});") for k in range(1, n)]
    p(f" always @(posedge g) q <= w{n-1}; endmodule")
if kind == "bits":     # riporto scritto bit per bit dentro un vettore, con un latch
    p(f"module bits(input clk, input en, input [{n-1}:0] a, input [{n-1}:0] b, output reg [{n-1}:0] q); reg le; always @* if (!clk) le = en; wire g = clk & le;")
    p(f" wire [{n}:0] c; wire [{n-1}:0] s; assign c[0] = le; genvar i; generate for (i = 0; i < {n}; i = i + 1) begin assign s[i] = a[i] ^ q[i] ^ c[i]; assign c[i+1] = a[i] & q[i] | c[i] & (a[i] ^ q[i]); end endgenerate")
    p(" always @(posedge g) q <= s; endmodule")
if kind == "rf":       # banco di registri fatto di latch
    p(f"module rf(input clk, input we, input [{n.bit_length()-2}:0] wa, input [{n.bit_length()-2}:0] ra, input [31:0] d, output [31:0] q); reg [31:0] m [0:{n-1}]; reg [31:0] dl; reg [{n-1}:0] sel;")
    p(f" always_latch if (!clk) dl = d; genvar i; generate for (i = 0; i < {n}; i = i + 1) begin always_latch if (!clk) sel[i] = we && wa == i; always_latch if (clk & sel[i]) m[i] = dl; end endgenerate assign q = m[ra]; endmodule")
if kind == "manyicg":
    p(f"module manyicg(input clk, input [{n-1}:0] en, input [15:0] a, output [15:0] o); wire [15:0] q [0:{n}]; assign q[0] = a; assign o = q[{n}]; genvar i; generate for (i = 0; i < {n}; i = i + 1) begin : u reg le; reg [15:0] r; always @* if (!clk) le = en[i] & q[i][0]; wire g = clk & le; always @(posedge g) r <= q[i] + r; assign q[i+1] = r; end endgenerate endmodule")
