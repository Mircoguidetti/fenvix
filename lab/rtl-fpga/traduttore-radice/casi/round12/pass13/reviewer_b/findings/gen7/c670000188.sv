module c670000188(input clk, input [62:0] a, input [62:0] b, input [2:0] s, input e, input rst, output [31:0] o_q2, output [62:0] o_p3);
 function automatic [62:0] f1(input [62:0] x, input [62:0] y); integer i; reg [62:0] t; begin t = 0; for (i=0;i<63;i=i+1) t[i] = x[62-i]; f1 = t ^ y; end endfunction
 integer i;
 logic lg; always_latch if (!clk) lg = e; wire gclk = clk & lg;
 logic [31:0] q2 = 1;
 always_ff @(posedge clk or posedge rst) if (rst) q2 <= 12; else begin q2[13:10] <= ({rst, e} * (e ^ a)); q2 <= ((^q2[5:0]) * (rst - rst)); if (s[0]) begin q2 <= (32'hffffffff ^ (1'b1 - b[41:2])); end else begin q2[20:2] <= ((32'hffffffff || 12'she) || $unsigned(s)); end end
 wire [62:0] p3; assign p3[7:0] = 0; assign p3[62:8] = rst;
 assign o_q2 = q2;
 assign o_p3 = p3;
endmodule
