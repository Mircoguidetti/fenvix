//C clk=6@1
module case_415100841(input clk, input f, rst, input [7:0] a, b, output logic [7:0] y0, y1, output [7:0] y2);
logic [7:0] m [4];
function automatic logic g(input logic [7:0] x); if (clk) return x[6]; return x[0]; endfunction
logic [7:0] t1 [2]; always_ff @(negedge clk) if (clk) t1[0] <= b;
logic [7:0] q2; always_ff @(negedge clk iff g(t1[1])) begin q2 <= t1[1] + b; end
logic d3 = 0; always_ff @(posedge clk) d3 = a[6];
logic [7:0] q4; always_ff @(posedge clk iff g(t1[0]) or posedge f) begin if (f) q4 <= 5; else begin if (^t1[1]) q4 <= {a[6:0], q2[0]}; else q4[3] <= f; end end
wire w5 = g(t1[0]);
logic [7:0] l6 = 1; always_latch if ((d3 ^ b[1])) l6[3:0] = a;
logic [7:0] q7 = 0; always_ff @(posedge clk) begin begin q7 <= m[q4[2:0]]; if (b[3]) m[l6[2:0]] <= l6; end end
always_ff @(posedge clk) y0 <= m[t1[0][2:0]];
always_comb y1 = a + t1[0];
assign y2 = m[q4[2:0]] ^ q7;
endmodule
