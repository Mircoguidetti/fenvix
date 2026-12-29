module p1(input logic clk, input logic [63:0] a, b, input logic [15:0] d, output logic [3:0] y); logic [16:1] v; always_ff @(posedge clk) v<=d; always_comb begin y=0; if (a == b) y = v[a +: 4]; end endmodule
module p2(input logic clk, input logic [63:0] a, b, input logic [15:0] d, output logic y); logic [16:1] v; always_ff @(posedge clk) v<=d; always_comb begin y=0; if (a == b) y = v[a+b]; end endmodule
module p3(input logic clk, input logic [71:0] tag, addr, input logic we, input logic [3:0] d, output logic [15:0] q); always_ff @(posedge clk) if (we && addr[71:3] == tag[71:3]) q[addr[2:0]+1 +: 4] <= d; endmodule
module p4(input logic clk, input logic [63:0] a, b, input logic [3:0] d, output logic [16:1] q); always_ff @(posedge clk) if (a > b) q[a +: 4] <= d; endmodule
module p5(input logic clk, input logic signed [63:0] a, b, input logic [3:0] d, output logic [16:1] q); always_ff @(posedge clk) if (a > b) q[a - b] <= d[0]; endmodule
