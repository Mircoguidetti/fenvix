module m620000088(input clk, ck2, rst, input [7:0] a, input [69:0] b, input [2:0] c, output [1:0] o_r0, output [4:0] o_r1, output [31:0] o_mo, output [4:0] o_w0, output [95:0] o_cb);
 function automatic signed [8:0] fn(input signed [16:0] x); fn = x[0] ? 3 : x; endfunction
 logic [1:0] r0;
 logic signed [4:0] r1;
 logic [31:0] m [0:4]; integer i; logic [31:0] mo; assign mo = m[c];
 wire signed [4:0] w0 = (a[c] ? !(mo) : 100'shef6cb2849245490d7870f381a);
 logic [95:0] cb; always_comb begin cb = 3'(b[c*2 +: 2]); casez (a) 8'b1???_???1: cb = ($signed(mo[c]) >>> $signed(r1[3])); 8'b01??????: cb = ~cb; default: cb = (64'h56287800841f032f & w0[1]); endcase end
 always_ff @(posedge ck2) begin r0 <= {3{r1}}; r1 <= $signed(~(c[2])); end
 always @(posedge clk) if (a[1]) m[c][23 +: 8] <= (r0 ? r1[4] : cb);
 assign o_r0 = r0; assign o_r1 = r1; assign o_mo = mo; assign o_w0 = w0; assign o_cb = cb;
endmodule
