module c4(input clk, input [2:0] i, input [7:0] d, input e, output logic [7:0] m [8], input [2:0] k, output [7:0] y);
 always @(posedge clk) m[0] <= d;
 always @(posedge clk) if ({i, 1'b0, i} >= 7'd4) m[i] <= ~d;
 assign y = m[k];
endmodule
