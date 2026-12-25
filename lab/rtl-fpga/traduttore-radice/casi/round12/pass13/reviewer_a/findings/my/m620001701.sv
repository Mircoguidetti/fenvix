module m620001701(input clk, ck2, rst, input [7:0] a, input [69:0] b, input [2:0] c, output [62:0] o_r0, output [15:0] o_r1, output [7:0] o_mo, output [30:0] o_w0, output [31:0] o_w1);
 function automatic [8:0] fn(input signed [95:0] x); fn = -x; endfunction
 logic signed [62:0] r0 = '1;
 logic [15:0] r1;
 logic [7:0] m [0:4]; integer i; logic [7:0] mo; assign mo = m[c];
 wire [30:0] w0 = $signed({r1, r1[6:4]});
 wire signed [31:0] w1 = (fn(c[0 +: 2]) * 77'(mo[5 +: 2]));
 always_ff @(posedge clk) begin r0 <= ((w0[c*1 +: 3] >>> 3) | (mo[1 +: 5] - c)); end
 always_ff @(posedge clk) begin r1[5:4] <= (r1 ^ 64'shad3fd06447650ee5); end
 always @(posedge clk) if (a[1]) m[c][0 +: 8] <= (b ^ w0[c*1 +: 1]);
 assign o_r0 = r0; assign o_r1 = r1; assign o_mo = mo; assign o_w0 = w0; assign o_w1 = w1;
endmodule
