module a27_clkdiv(input clk, input [7:0] d, output reg [7:0] q, output reg [7:0] r);
reg div; always @(posedge clk) begin div <= ~div; r <= d; end
always @(posedge div) q <= r;
endmodule
