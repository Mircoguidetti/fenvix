module sb1(input clk, d, input signed [31:0] a, input [31:0] u, input [7:0] e, output logic [15:0] v);
wire signed [31:0] x = a; wire signed [31:0] n = 32'(signed'(a[6:0])); wire [15:0] s = a[15:0]; wire signed [15:0] t = a[24:9]; int q; assign q = a;
always_comb begin v[7:0] = 0; if (x < 0) begin end else if (x > 7) begin end else v[x] = d; end
always_comb v[15:8] = e;
endmodule
