//C clk=2 
module aload(input clk, input ld, input clr_n, input [7:0] d, output reg [7:0] q, output reg [7:0] r, output tc); always @(posedge clk or posedge ld or negedge clr_n) if (!clr_n) q <= 0; else if (ld) q <= d; else q <= q + 1; assign tc = &q; always @(posedge clk or posedge tc) if (tc) r <= q; else r <= r - 1; endmodule
