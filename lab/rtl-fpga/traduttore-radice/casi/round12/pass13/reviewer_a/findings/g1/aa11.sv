module aa11(input clk, input [7:0] a, output logic [7:0] y);
 parameter DEBUG = 0; wire on = 1;
 always_ff @(posedge clk or posedge on) if (on) y <= 3; else y <= a;
 generate if (DEBUG) begin real r; always @(posedge clk) r = r + 1.5; end endgenerate
 initial begin if (DEBUG) begin #5; $finish; end end
endmodule
