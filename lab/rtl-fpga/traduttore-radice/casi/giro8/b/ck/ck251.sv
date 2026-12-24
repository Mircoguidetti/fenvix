module ck251_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t = 42;
  always @(negedge ck) if (en) o <= x ^ t;
  always @(posedge ck) t <= t + x; assign z = t;
endmodule
module ck251(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [0:0] y_r0, output [7:0] y_r1, output [0:0] y_r2, output [7:0] y_r3, output [3:0] y_r4, output [15:0] y_r5, output [7:0] y_r6, output [7:0] y_mq);
  wire ri = !rst_n;
  wire [7:0] o00, z00; ck251_c0 #(3) u00 (.ck(ck2), .r(rst), .en(b), .x(d), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck251_c0 #(3) u01 (.ck(clk), .r(rst), .en(b), .x({b, b}), .o(o01), .z(z01));
  reg [0:0] r0;
  always @(posedge clk) case (c[1:0]) 0: r0 <= b; 1: r0 <= o01; 3: r0 <= ~r0; endcase
  reg [7:0] r1;
  always @(posedge ck2, negedge rst_n) if (rst_n == 0) r1 <= 8'd151; else begin if (a) r1 <= ((c ^ d) ? (o00 & 9) : (o01 ? c : c)); else if (b) r1 <= r1 + 1; end
  reg [0:0] r2 = 1;
  always @(negedge clk) if (rst == 1'b1) r2 <= 1'd0; else r2 <= ((r0 ^ o01) >> 1);
  reg [7:0] r3;
  always @(posedge clk) if (rst_n == 0) r3 <= 8'd205; else if (a) r3 <= ~(o00);
  reg [3:0] r4 = 4;
  always @(posedge clk) begin if (a) r4 <= e; else if (b) r4 <= r4 + 1; end
  reg [15:0] r5;
  always @(posedge ck2) case (c[1:0]) 0: r5 <= ((o00 + 8'd87) ^ (4'd0 - z00)); 1: r5 <= ((z00 & 8'd172) < (z01 - b)); 3: r5 <= ~r5; endcase
  reg [7:0] r6;
  always @(posedge ri, negedge clk) if (ri) r6 <= 8'd253; else r6 <= ~(d);
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= (c >> 1); always @(negedge clk) mq <= m[c[3:2]];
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
  assign y_mq = mq;
endmodule
