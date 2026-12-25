module t(input clk, input [2:0] p, input [7:0] d, output logic [7:0] o); wire [7:0] #1 w = d; reg [7:0] q; always @(posedge clk) q<=w; assign o=q; endmodule
