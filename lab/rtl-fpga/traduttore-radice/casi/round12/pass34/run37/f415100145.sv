//C clk=6@1
module case_415100145(input clk, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [5];
function automatic logic g(input logic [7:0] x); if (f) return x[0]; return ^x; endfunction
wire [7:0] v1 = a;
logic [7:0] q2 = '1; always_ff @(posedge clk or posedge rst) begin if (rst) q2 <= a; else begin if ((b[1] ^ b[1])) q2 <= b; else q2[1] <= b[1]; end end
logic [7:0] l3 = '1; always_latch if (b[5]) l3[3:0] = a + q2;
logic d4 = 0; always_ff @(negedge b[1]) d4 <= (a[0] & b[1]);
logic [7:0] q5 = 0; always_ff @(negedge clk or posedge a[0]) begin if (a[0]) q5 <= 0; else begin if (g(q2)) q5 <= b; else q5[2] <= ^v1; end end
logic [7:0] q6 = 1; always_ff @(negedge clk) begin if (^l3) q6 <= a ^ {8{^v1}}; else q6[1] <= (a[0] | a[0]); end
logic [7:0] q7 = 1; always_ff @(posedge clk) begin if (l3[4]) q7 <= ((clk & a[0]) ? a : b); else q7[3] <= g(l3); end
always_ff @(posedge clk) y0 <= {l3[6:0], (d4 | a[0])};
always_ff @(negedge clk iff q7[1]) y1 <= y1 + b;
assign y2 = m[v1[2:0]] ^ q7;
endmodule
