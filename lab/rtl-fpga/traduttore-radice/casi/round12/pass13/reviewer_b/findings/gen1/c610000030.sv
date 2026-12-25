module c610000030(input clk, input [62:0] a, input [62:0] b, input [2:0] s, input e, input rst, output [31:0] o_p2, output [7:0] o_q3, output [7:0] o_q4);
 function automatic [65:0] f1(input [62:0] x, input [65:0] y); reg [65:0] t; begin case (x[1:0]) 0: begin t = y; f1 = t; end 1: f1 = x; default: begin t = (64'(x) - $unsigned(y[51:51])); f1 = t + 1; end endcase end endfunction
 wire [31:0] p2; assign p2[5:0] = '1; assign p2[31:6] = f1((e <= s), (rst ? rst : b));
 logic signed [7:0] q3;
 initial q3 <= 4;
 always @(posedge clk) begin for (int i=0;i<8;i++) q3[i] <= b[i%63] ^ s[i%3]; end
 logic [7:0] q4;
 always_ff @(negedge clk or posedge rst) if (rst) q4 <= 15; else begin if (a[0]) begin q4[6:2] <= f1(q3, (|e)); end else begin q4 <= (|b[12:3]); q4 <= f1($unsigned(q4[5:1]), rst); q4 <= q4[s]; end end
 assign o_p2 = p2;
 assign o_q3 = q3;
 assign o_q4 = q4;
endmodule
