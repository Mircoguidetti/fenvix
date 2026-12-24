module ck126_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck126(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [4:0] y_r0, output [0:0] y_r1, output [7:0] y_r2, output [15:0] y_r3, output [7:0] y_r4, output [15:0] y_r5);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck126_c0 u00 (.ck(ck2), .r(rst), .en(a), .x(5), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck126_c0 #(3) u01 (.ck(clk), .r(rst), .en(b), .x(4'd10), .o(o01), .z(z01));
  reg [4:0] r0 = 20;
  always @(negedge rst_n or negedge clk) begin begin if (a) r0 <= (8'd145 == (a + 8'd30)); else if (b) r0 <= r0 + 1; end if (~rst_n) r0 <= 5'd13; end
  reg [0:0] r1;
  initial r1 = 0;
  always @(posedge clk) case ({a, b}) 0: r1 <= ((b == r0) - z01); 1: r1 <= r0; 3: r1 <= ~r1; endcase
  reg [7:0] r2 = 125;
  always @(posedge clk) if (b) r2[3:0] <= ((z00 == z01) ? (z01 ^ a) : (9 < o00));
  always @(posedge clk) if (a) r2[7:4] <= e;
  reg [15:0] r3;
  initial r3 = 58715;
  always @(negedge rj, posedge clk) if (~rj) r3 <= 16'd63379; else r3 <= (1'd0 ? (r2 + o01) : (d >> 1));
  reg [7:0] r4;
  initial r4 = 126;
  always @(posedge ck2 or negedge rst_n) if (rst_n == 0) r4 <= 8'd197; else r4 <= (r2 ? r3 : (9 + r3));
  reg [15:0] r5;
  always @(negedge rst_n, posedge ck2) if (rst_n == 0) r5 <= 16'd19517; else case (c[1:0]) 0: r5 <= (~d < 1'd1); 1: r5 <= (~a ? c : 3); 3: r5 <= ~r5; endcase
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
  assign y_r5 = r5;
endmodule
