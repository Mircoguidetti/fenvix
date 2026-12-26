
module t(input clk, input [7:0] a, b, input signed [7:0] s, q, input [31:0] w, input c, output logic [31:0] o, e);
logic signed [99:0] x; assign x = {w, w, w, 4'hf}; wire signed [99:0] y = x >>> a[6:0]; assign o = y[31:0]; wire [227:0] z = {{128{w[31]}}, x}; assign e = 32'(z >> a[6:0]);
endmodule
