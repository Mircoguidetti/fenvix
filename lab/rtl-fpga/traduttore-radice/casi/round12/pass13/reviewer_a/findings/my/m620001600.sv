module m620001600(input clk, ck2, rst, input [7:0] a, input [32:0] b, input [2:0] c, output [95:0] o_r0, output [16:0] o_r1, output [15:0] o_r2, output [71:0] o_mo, output [69:0] o_w0, output [63:0] o_w1, output [30:0] o_w2, output [63:0] o_w3, output [31:0] o_cb);
 function automatic [8:0] fn(input signed [99:0] x); fn = x >>> 2; endfunction
 logic signed [95:0] r0 = 1;
 logic [16:0] r1 = '1;
 logic signed [15:0] r2 = 1;
 logic [71:0] m [0:7]; integer i; logic [71:0] mo; assign mo = m[c];
 wire [69:0] w0 = ((r1[c] & b) >>> c);
 wire signed [63:0] w1 = (r1[c] ? (b[c*2 +: 7] + r2[7:2]) : (c - r2[13:12]));
 wire [30:0] w2 = {3{b[7:3]}};
 wire signed [63:0] w3 = ((b % (a|1)) != (w0[c*2 +: 1] | b[25:21]));
 logic [31:0] cb; always_comb begin cb = (c ? w2[c*1 +: 2] : 31'sh61d3041a); for (int j=0;j<8;j++) if (a[j]) cb[j] = !cb[j]; end
 always_ff @(posedge ck2 or posedge rst) begin if (rst) begin r2 <= 0; r1 <= 5; end else begin r2[3:1] <= fn(r1); r1[11:10] <= w2[c*1 +: 4]; end end
 always_ff @(posedge clk) begin if (rst) begin r0 <= 1; end else begin case (c) 0: r0 <= {cb[8:5], 31'h5922fce5}; 1,2: r0 <= r0 + 1; default: if (r0) r0 <= (r1 | r0); endcase end end
 always @(posedge clk) begin if (a[0]) m[c] <= (cb[c] + w0[21:4]); if (rst) for (i=0;i<8;i=i+1) m[i] <= 0; end
 assign o_r0 = r0; assign o_r1 = r1; assign o_r2 = r2; assign o_mo = mo; assign o_w0 = w0; assign o_w1 = w1; assign o_w2 = w2; assign o_w3 = w3; assign o_cb = cb;
endmodule
