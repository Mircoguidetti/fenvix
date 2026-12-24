module ck250_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 7; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + 1; assign z = t;
endmodule
module ck250(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [3:0] y_r0, output [15:0] y_r1, output [7:0] y_r2, output [3:0] y_r3, output [7:0] y_r4, output [4:0] y_r5);
  wire [2:0] o00, z00; ck250_c0 u00 (.ck(clk), .r(rst), .en(b), .x(b), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck250_c0 #(3) u01 (.ck(ck2), .r(rst_n), .en(b), .x((e < (c == c))), .o(o01), .z(z01));
  reg [3:0] r0 = 6;
  always @(negedge clk) if (~rst_n) r0 <= 4'd0; else case ({a, b}) 0: r0 <= (e ^ (o01 == e)); 1: r0 <= ((e ? o01 : a) == (b < d)); 3: r0 <= ~r0; endcase
  reg [15:0] r1;
  always @(negedge ck2) begin if (b) r1[2:0] <= d; if (a) r1[15:3] <= ((o01 - a) >> 1); end
  reg [7:0] r2;
  always @(negedge ck2) case (c[1:0]) 0: r2 <= ((o01 >> 1) & 1'd1); 1: r2 <= ((r0 < o01) < (z00 < r1)); 3: r2 <= ~r2; endcase
  reg [3:0] r3;
  always @(posedge clk or negedge rst_n) if (rst_n == 1'b0) r3 <= 4'd14; else r3 <= {r2, z01};
  reg [7:0] r4 = 163;
  always @(posedge ck2 or negedge rst_n) if (rst_n == 1'b0) r4 <= 8'd231; else case (c[1:0]) 0: r4 <= {o01, a}; 1: r4 <= r3; 3: r4 <= ~r4; endcase
  reg [4:0] r5 = 3;
  always @(posedge rst or posedge clk) if (rst == 1'b1) r5 <= 5'd28; else begin if (a) r5 <= z01; else if (b) r5 <= r5 + 1; end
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
