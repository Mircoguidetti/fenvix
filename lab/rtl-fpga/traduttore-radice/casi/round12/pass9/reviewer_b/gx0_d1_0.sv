module t(input clk, input [255:0] in, output [7:0] o0);
logic [63:0] a, b; logic c; always_ff @(posedge clk) begin a <= in[63:0]; b <= in[127:64]; c <= in[200]; end
wire [96:0] e = {1'b0, a, 32'd0} - {1'b0, b, 32'd1}; assign o0 = (e[96] ~^ c) ? 8'd17 : 8'd19;
endmodule
