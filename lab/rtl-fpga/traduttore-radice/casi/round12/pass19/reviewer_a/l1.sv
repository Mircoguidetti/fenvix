module t_v1(input clk, input rst, input [7:0] a, output logic [7:0] y, z); // immediate assertion action with a register, used by logic
  always_ff @(posedge clk) begin y <= a; assert (y != a) z <= z + 1; else z <= 0; end
endmodule
module t_v2(input clk, input rst, input [7:0] a, output logic [7:0] y, z);
  always_ff @(posedge clk) y <= a; assert property (@(posedge clk) disable iff (rst) a[0] |=> y[1]) z <= y; else z <= ~y;
endmodule
module t_v3(input clk, input rst, input [7:0] a, output logic [7:0] y, z);
  default clocking @(posedge clk); endclocking default disable iff (rst); assert property (a[0] |-> ##1 a[1]) else z <= z + 1; assign y = a;
endmodule
module t_v4(input clk, input rst, input [7:0] a, output logic [7:0] y, z);
  sequence s; a[0] ##1 a[1]; endsequence property p; @(posedge clk) s |-> a[2]; endproperty assert property (p) else z <= z + 1; assign y = a;
endmodule
module t_v5(input clk, input rst, input [7:0] a, output logic [7:0] y, z);
  assume property (@(posedge clk) a != 3) else z <= z + 1; assign y = a;
endmodule
module t_v6(input clk, input rst, input [7:0] a, output logic [7:0] y, z);
  always_ff @(posedge clk) y <= a; assert property (@(posedge clk) a[0]) else z <= y; always_ff @(posedge clk) if (z == 3) z <= 0;
endmodule
module t_v7(input clk, input rst, input [7:0] a, output logic [7:0] y, z);
  always_ff @(posedge clk) if (a[0]) y <= a; assert property (@(posedge clk) y != 5) else z = z + 1;
endmodule
module t_v8(input clk, input rst, input [7:0] a, output logic [7:0] y, z);
  always @(posedge clk) y = a; assert property (@(posedge clk) y != 5) else z = z + 1;
endmodule
module t_v9(input clk, input rst, input [7:0] a, output logic [7:0] y, z);
  wire [7:0] w = a + 1; assert property (@(posedge clk) w != 5) else z = z + 1; assert property (@(posedge clk) $stable(a) || a[0]) y <= y + 1;
endmodule
module t_va(input clk, input rst, input [7:0] a, output logic [7:0] y, z);
  always_ff @(posedge clk) begin y <= a; if (a[1]) assert property (y[0]) else z <= z + 1; end
endmodule
