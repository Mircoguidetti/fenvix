module m620001700(input clk, ck2, rst, input [7:0] a, input [15:0] b, input [2:0] c, output [62:0] o_r0, output [64:0] o_r1, output [30:0] o_r2, output [7:0] o_r3, output [30:0] o_r4, output [7:0] o_mo, output [7:0] o_w0, output [62:0] o_w1, output [31:0] o_w2, output [4:0] o_cb);
 function automatic [8:0] fn(input signed [16:0] x); fn = -x; endfunction
 logic signed [62:0] r0;
 logic signed [64:0] r1 = 1;
 logic [30:0] r2 = '1;
 logic signed [7:0] r3 = 1;
 logic [30:0] r4 = '1;
 logic [7:0] m [0:2]; integer i; logic [7:0] mo; assign mo = m[c];
 wire [7:0] w0 = (mo[2 +: 2] % (b[7:0]|8'd1));
 wire [62:0] w1 = ($signed(mo[c]) & $signed(w0[3:1]));
 wire [31:0] w2 = (c[2:1] || r3);
 logic [4:0] cb; always_comb begin cb = $signed(31'h2a5a370c); case (c) 0,1: cb = (5'sh1 % (a|1)); 3: cb = cb + 1; default: ; endcase end
 always_ff @(posedge clk) begin r4[11:5] <= ^(c[0 +: 1]); if (r4) r1 <= ((32'he70bbf53 ^ mo[c]) << c); else r1 <= (w0[6:3] / 4'he ); end
 always_ff @(posedge ck2 or posedge rst) begin if (rst) begin r2 <= 5; end else begin case (c) 0: r2 <= ($signed(mo) < $signed(b[11:2])); 1,2: r2 <= r2 + 1; default: if (r1[21:13]) r2 <= (r2[22:0] ^ cb); endcase end end
 always_ff @(posedge clk or posedge rst) begin if (rst) begin r0 <= 5; r3 <= 0; end else begin r0 <= fn((5'h11 + r2)); r3 <= $onehot((w1[c] ? r0[c*1 +: 1] : w2[c])); end end
 always_ff @(posedge clk) m[c] <= $onehot(w0[3:2]);
 assign o_r0 = r0; assign o_r1 = r1; assign o_r2 = r2; assign o_r3 = r3; assign o_r4 = r4; assign o_mo = mo; assign o_w0 = w0; assign o_w1 = w1; assign o_w2 = w2; assign o_cb = cb;
endmodule
