module ck137_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 0; else if (en) o <= x ^ t;
  always @(posedge ck) t <= t + I; assign z = t;
endmodule
module ck137(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [4:0] y_r0, output [4:0] y_r1, output [3:0] y_r2, output [4:0] y_r3, output [4:0] y_r4);
  wire [2:0] o00, z00; ck137_c0 #(3) u00 (.ck(ck2), .r(rst), .en(a), .x(({d, e} ^ (d ? c : 0))), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck137_c0 #(3) u01 (.ck(clk), .r(rst_n), .en(a), .x((e ^ (c == e))), .o(o01), .z(z01));
  reg [4:0] r0;
  initial r0 = 15;
  always @(posedge clk) begin if (a) r0 <= c; else if (b) r0 <= r0 + 1; end
  reg [4:0] r1;
  always @(posedge ck2, posedge rst) if (rst != 0) r1 <= 5'd12; else case (c[1:0]) 0: r1 <= ((1'd0 ? z01 : o00) ? d : (c ^ 1'd0)); 1: r1 <= e; 3: r1 <= ~r1; endcase
  reg [3:0] r2 = 14;
  always @(posedge ck2) case ({a, b}) 0: r2 <= ((z01 == 8'd202) | (e + d)); 1: r2 <= ~(b >> 1); 3: r2 <= ~r2; endcase
  reg [4:0] r3 = 23;
  always @(negedge rst_n or negedge clk) if (!rst_n) r3 <= 5'd30; else if (a) r3 <= 1;
  reg [4:0] r4 = 30;
  always @(negedge ck2, negedge rst_n) begin begin if (a) r4 <= d; else if (b) r4 <= r4 + 1; end if (rst_n == 0) r4 <= 5'd4; end
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
endmodule
