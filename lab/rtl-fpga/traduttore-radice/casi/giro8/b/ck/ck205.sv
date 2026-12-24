module ck205_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck205(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [0:0] y_r0, output [4:0] y_r1, output [15:0] y_r2, output [4:0] y_r3, output [15:0] y_r4, output [3:0] y_r5);
  wire ri = ~rst_n;
  wire rj; assign rj = ~rst;
  wire rk = rst;
  wire [7:0] o00, z00; ck205_c0 u00 (.ck(ck2), .r(rst), .en(1'b1), .x((8'd181 & 9)), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck205_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(1'b1), .x(d), .o(o01), .z(z01));
  reg [0:0] r0 = 0;
  always @(posedge rst or posedge ck2) if (rst != 0) r0 <= 1'd0; else case ({a, b}) 0: r0 <= (z00 < (e & c)); 1: r0 <= ((c & b) ^ a); 3: r0 <= ~r0; endcase
  reg [4:0] r1 = 15;
  always @(posedge clk) begin if (a) r1 <= ((d - c) - r0); else if (b) r1 <= r1 + 1; end
  reg [15:0] r2 = 42805;
  always @(negedge ck2) if (rk) r2 <= 16'd46719; else case ({a, b}) 0: r2 <= ((r1 + c) ^ {r0, z01}); 1: r2 <= ((8'd186 ^ a) < (0 - a)); 3: r2 <= ~r2; endcase
  reg [4:0] r3 = 2;
  always @(posedge ri, posedge ck2) if (ri) r3 <= 5'd11; else case ({a, b}) 0: r3 <= ((z01 | 4'd4) < (o01 + o01)); 1: r3 <= ~((c ^ r0)); 3: r3 <= ~r3; endcase
  reg [15:0] r4;
  always @(posedge ck2) if (~rj) r4 <= 16'd17257; else if (b) r4 <= {r2, r2};
  reg [3:0] r5;
  always @(posedge clk or posedge ri) if (ri) r5 <= 4'd4; else case (c[1:0]) 0: r5 <= ((z01 == o00) == (r1 >> 1)); 1: r5 <= {r0, r2}; 3: r5 <= ~r5; endcase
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
