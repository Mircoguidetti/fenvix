module ck130_c0 #(parameter [7:0] I = 0) (input ck, input r, input en, input [7:0] x, output reg [7:0] o, output [7:0] z);
  reg [7:0] t;
  always @(posedge ck or negedge r) if (!r) o <= 144; else if (en) o <= x ^ t;
  always @(negedge ck) t <= t + x; assign z = t;
endmodule
module ck130(input clk, input ck2, input rst, input rst_n, input a, input b, input [3:0] c, input [7:0] d, input [7:0] e, output [7:0] y_o00, output [7:0] y_z00, output [7:0] y_o01, output [7:0] y_z01, output [0:0] y_r0, output [4:0] y_r1, output [3:0] y_r2, output [7:0] y_r3, output [0:0] y_r4, output [7:0] y_mq);
  wire [7:0] o00, z00; ck130_c0 #(3) u00 (.ck(clk), .r(rst), .en(a), .x(8), .o(o00), .z(z00));
  wire [7:0] o01, z01; ck130_c0 #(3) u01 (.ck(ck2), .r(rst_n), .en(1'b1), .x((d | 4'd9)), .o(o01), .z(z01));
  reg [0:0] r0;
  initial r0 = 1;
  always @(negedge clk) if (rst & 1'b1) r0 <= 1'd0; else case (c[1:0]) 0: r0 <= ((1'd0 >> 1) ^ (1'd1 ^ c)); 1: r0 <= (e < e); 3: r0 <= ~r0; endcase
  reg [4:0] r1;
  always @(posedge rst, posedge ck2) if (rst == 1'b1) r1 <= 5'd19; else case (c[1:0]) 0: r1 <= ~z01; 1: r1 <= ((d & e) ^ ~d); 3: r1 <= ~r1; endcase
  reg [3:0] r2;
  initial r2 = 8;
  always @(posedge clk) if (rst) r2 <= 4'd12; else r2 <= {o00, c};
  reg [7:0] r3;
  initial r3 = 197;
  always @(negedge rst_n or posedge ck2) if (~rst_n) r3 <= 8'd49; else case ({a, b}) 0: r3 <= (4'd7 >> 1); 1: r3 <= (b - (e - o00)); 3: r3 <= ~r3; endcase
  reg [0:0] r4 = 0;
  always @(posedge clk, negedge rst_n) if (rst_n == 0) r4 <= 1'd1; else if (a) r4 <= {d, c};
  reg [7:0] m [0:3]; reg [7:0] mq; always @(posedge ck2) if (a) m[c[1:0]] <= r0; always @(negedge clk) mq <= m[c[3:2]];
  assign y_o00 = o00;
  assign y_z00 = z00;
  assign y_o01 = o01;
  assign y_z01 = z01;
  assign y_r0 = r0;
  assign y_r1 = r1;
  assign y_r2 = r2;
  assign y_r3 = r3;
  assign y_r4 = r4;
  assign y_mq = mq;
endmodule
