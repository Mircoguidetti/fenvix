module syn(input clk, arst_n, output logic rst); logic [1:0] s; always_ff @(posedge clk or negedge arst_n) if (!arst_n) s <= 0; else s <= {s[0], 1'b1}; assign rst = ~s[1]; endmodule
module ct4(input clk, input [3:0] a, output logic [3:0] y, output logic [3:0] z);
 parameter EN = 0; wire bypass = EN; wire rst = ~bypass; always @(posedge clk or posedge rst) if (rst) y <= 4'd9; else y <= a; assign z = y + a;
endmodule
