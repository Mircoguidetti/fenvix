module ck109_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck109(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [15:0] y_r0, output [3:0] y_r1, output [15:0] y_r2, output [0:0] y_r3, output [15:0] y_r4, output [7:0] y_r5);
  wire ri = ~rst_n;
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck109_c0 #(3) u00 (.ck(ck2), .r(rst_n), .en(a), .x(1'd0), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck109_c0 #(3) u01 (.ck(ck2), .r(rst), .en(1'b1), .x(((4 ? 1'd1 : z00) >> 1)), .o(o01), .z(z01));
  reg [15:0] r0;
  always @(posedge clk) begin if (a) r0 <= (1'd1 + o00); else if (b) r0 <= r0 + 1; end
  reg [3:0] r1;
  initial r1 = 13;
  always @(negedge rj, posedge ck2) begin case (c[1:0]) 0: r1 <= ((a >> 1) >> 1); 1: r1 <= r0; 3: r1 <= ~r1; endcase if (~rj) r1 <= 4'd9; end
  reg [15:0] r2;
  always @(negedge rst_n, posedge clk) if (rst_n == 1'b0) r2 <= 16'd7746; else r2 <= (c ? {c, e} : d);
  reg [0:0] r3;
  always @(posedge clk) if (!rst_n || 1'b0) r3 <= 1'd1; else begin if (a) r3 <= o01; else if (b) r3 <= r3 + 1; end
  reg [15:0] r4;
  initial r4 = 28596;
  always @(posedge clk) if (ri == 1) r4 <= 16'd58416; else begin if (a) r4 <= c; else if (b) r4 <= r4 + 1; end
  reg [7:0] r5;
  always @(posedge clk) if (a) r5 <= ((d >> 1) & (e == z00));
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
