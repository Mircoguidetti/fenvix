module ck21_c0 #(parameter [2:0] I = 0) (input ck, input r, input en, input [2:0] x, output reg [2:0] o, output [2:0] z);
  reg [2:0] t;
  always @(negedge ck or posedge r) if (r) o <= 2; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck21(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [2:0] y_o00, output [2:0] y_z00, output [2:0] y_o01, output [2:0] y_z01, output [4:0] y_r0, output [3:0] y_r1, output [4:0] y_r2, output [4:0] y_r3, output [7:0] y_mq);
  wire ri = !rst_n;
  wire [2:0] o00, z00; ck21_c0 #(3) u00 (.ck(clk), .r(rst), .en(b), .x(b), .o(o00), .z(z00));
  wire [2:0] o01, z01; ck21_c0 #(3) u01 (.ck(clk), .r(rst), .en(a), .x(z00), .o(o01), .z(z01));
  reg [4:0] r0;
  initial r0 = 1;
  always @(negedge ck2 or posedge rst) if (rst) r0 <= 5'd16; else begin if (a) r0 <= ((o00 & 1'd1) < {d, b}); else if (b) r0 <= r0 + 1; end
  reg [3:0] r1;
  always @(posedge ri, posedge clk) begin case (c[1:0]) 0: r1 <= r0; 1: r1 <= o00; 3: r1 <= ~r1; endcase if (ri) r1 <= 4'd13; end
  reg [4:0] r2;
  always @(posedge clk, posedge ri) if (ri) r2 <= 5'd22; else begin if (a) r2 <= (~r0 >> 1); else if (b) r2 <= r2 + 1; end
  reg [4:0] r3;
  initial r3 = 7;
  always @(posedge rst or negedge clk) if (rst & 1'b1) r3 <= 5'd18; else r3 <= ((d ? r0 : r1) ^ r3);
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= (a ^ (b ^ r2)); always @(negedge clk) mq <= m[c[3:2]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_mq = mq;
endmodule
