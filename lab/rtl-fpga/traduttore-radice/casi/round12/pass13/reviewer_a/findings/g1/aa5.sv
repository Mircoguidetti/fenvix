module aa5(input clk, input [1:0] a, input [7:0] d, output logic [7:0] y);
 logic [7:0] m [0:3]; initial begin m[0] = 5; m[1] = 6; m[2]=7; m[3]=9; m[0] <= 1; end
 logic r=0; logic [7:0] o; always @(posedge clk) begin r <= 1; o <= m[a]; end
 always_latch if (!r) y = m[0];
endmodule
