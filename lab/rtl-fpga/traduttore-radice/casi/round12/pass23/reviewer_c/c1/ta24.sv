
module ta24(input clk, en, input [15:0] a, b, output logic [63:0] y, e); logic [7:0] m[4]; always_ff @(posedge clk) begin m[1:3]<=m[0:2]; m[0]<=a; end assign y={m[3],m[0]}; logic [31:0] r=0; always_ff @(posedge clk) r<={r[23:0],a[7:0]}; assign e={r[31:24],r[7:0]}; endmodule 
