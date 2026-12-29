//C clk=2@0,en=2@0
module case_415100530(input clk, input en, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [4];
function automatic logic g(input logic [7:0] x); if (f) return x[1]; return ^x; endfunction
logic l1; always_latch if (clk) l1 = (en & en);
logic l2; always_latch if (en) l2 = (en | a[0]);
wire [7:0] v3 = b ^ {8{^a}};
logic [7:0] l4 = 1; always_latch if ((a[0] | l1)) l4[3:0] = {b[6:0], clk};
always_ff @(posedge en) y0 <= b;
always_comb y1 = a + a;
assign y2 = m[l4[2:0]] ^ l4;
endmodule
