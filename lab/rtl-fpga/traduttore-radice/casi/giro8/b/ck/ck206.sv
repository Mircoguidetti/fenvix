module ck206_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t = 7;
  always @(posedge ck or negedge r) if (!r) o <= 4; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck206_c1 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 7; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + 1; assign z = t;
endmodule
module ck206(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [2:0] y_o10, output [2:0] y_z10, output [2:0] y_o11, output [2:0] y_z11, output [7:0] y_r0, output [7:0] y_r1, output [15:0] y_r2, output [0:0] y_r3, output [0:0] y_r4, output [4:0] y_r5);
  wire ri = ~(rst_n);
  wire rj; assign rj = ~rst;
  wire [2:0] o00, z00; ck206_c0 #(3) u00 (.ck(clk), .r(rst_n), .en(1'b1), .x(c), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck206_c0 u01 (.ck(clk), .r(rst_n), .en(1'b1), .x(b), .o(o01), .z(z01));
  wire [2:0] o10, z10; ck206_c1 u10 (.ck(ck2), .r(rst), .en(a), .x(((o01 & 8'd79) & {c, b})), .o(o10), .z(z10));
  wire [2:0] o11, z11; ck206_c1 u11 (.ck(clk), .r(rst_n), .en(b), .x(~(a)), .o(o11), .z(z11));
  reg [7:0] r0;
  always @(negedge clk or posedge rst) if (rst & 1'b1) r0 <= 8'd110; else case (c[1:0]) 0: r0 <= b; 1: r0 <= ~(o10); 3: r0 <= ~r0; endcase
  reg [7:0] r1;
  always @(negedge rst_n, posedge clk) if (!rst_n) r1 <= 8'd89; else if (a) r1 <= ((o00 >> 1) ? (o01 < 8'd95) : (z10 ^ a));
  reg [15:0] r2;
  always @(posedge rst or negedge clk) if (rst == 1'b1) r2 <= 16'd61657; else begin if (a) r2 <= {c, r1}; else if (b) r2 <= r2 + 1; end
  reg [0:0] r3;
  always @(negedge clk or negedge rj) if (!rj) r3 <= 1'd1; else if (a) r3 <= (~(r2) < (z00 >> 1));
  reg [0:0] r4;
  always @(posedge clk) begin if (a) r4 <= ({b, r3} >> 1); else if (b) r4 <= r4 + 1; end
  reg [4:0] r5;
  always @(negedge clk) if (!rj) r5 <= 5'd12; else if (b) r5 <= ((r3 - r3) | (o11 + o11));
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_o10 = o10;
  assign y_z10 = z10;
  assign y_o11 = o11;
  assign y_z11 = z11;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
  assign y_r5 = r5;
endmodule
