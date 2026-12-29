module t(input clk, input [7:0] d, input [1:0] s, output logic [7:0] y [0:3], output logic [7:0] z [0:1]);
 logic [7:0] a [0:3]; always_ff @(posedge clk) begin a[0] <= d; a[1:3] <= a[0:2]; end assign y = a; assign z = a[1:2]; endmodule
