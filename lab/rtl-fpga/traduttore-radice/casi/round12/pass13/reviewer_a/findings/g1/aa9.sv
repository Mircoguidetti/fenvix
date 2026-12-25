module aa9(input clk, input [7:0] a, output logic [7:0] y);
 parameter DEBUG = 0; wire on = 1;
 always_ff @(posedge clk or posedge on) if (on) y <= 3; else y <= a;
 logic [7:0] z; event e;
 always @(posedge clk) if (DEBUG != 0) begin z = $random; ->e; end
endmodule
