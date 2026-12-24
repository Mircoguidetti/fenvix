// @ clkdiv rst_n clk=2
module clkdiv(input clk, input rst_n, input [7:0] d, output reg [7:0] q);
reg div; always @(posedge clk or negedge rst_n) if (!rst_n) div <= 0; else div <= ~div;
always @(posedge div or negedge rst_n) if (!rst_n) q <= 0; else q <= q + d;
endmodule
