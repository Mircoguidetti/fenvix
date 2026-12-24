module ck229_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck229(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [7:0] y_r0, output [15:0] y_r1, output [0:0] y_r2, output [0:0] y_r3, output [4:0] y_r4, output [15:0] y_r5, output [15:0] y_r6);
  wire [7:0] o00, z00; ck229_c0 u00 (.ck(clk), .r(rst), .en(b), .x(((8'd253 + a) & (e & e))), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck229_c0 u01 (.ck(ck2), .r(rst), .en(1'b1), .x(a), .o(o01), .z(z01));
  reg [7:0] r0;
  always @(posedge clk, negedge rst_n) if (~rst_n) r0 <= 8'd64; else case ({a, b}) 0: r0 <= {z00, z00}; 1: r0 <= {d, c}; 3: r0 <= ~r0; endcase
  reg [15:0] r1;
  always @(posedge ck2) r1 <= o00;
  reg [0:0] r2;
  always @(posedge clk) if (a) r2 <= r1;
  reg [0:0] r3;
  always @(negedge rst_n or posedge ck2) if (!rst_n) r3 <= 1'd0; else begin if (a) r3 <= (a | a); else if (b) r3 <= r3 + 1; end
  reg [4:0] r4;
  always @(posedge clk) case (c[1:0]) 0: r4 <= z01; 1: r4 <= ~(e); 3: r4 <= ~r4; endcase
  reg [15:0] r5;
  always @(posedge clk) if (!rst_n) r5 <= 16'd13118; else r5 <= ((r1 < r1) == o01);
  reg [15:0] r6;
  always @(posedge clk or posedge rst) if (rst & 1'b1) r6 <= 16'd10939; else begin if (a) r6 <= (r5 ? (r0 < 8'd137) : {r1, o01}); else if (b) r6 <= r6 + 1; end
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
  assign y_r6 = r6;
endmodule
