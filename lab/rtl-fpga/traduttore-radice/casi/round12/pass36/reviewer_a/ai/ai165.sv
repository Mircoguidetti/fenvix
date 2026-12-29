module ai165(input logic clk, ck2, rst_n, input logic [31:0] a, input logic signed [31:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [2:0] o1, output logic [15:0] o2, output logic [7:0] o3);
 logic [7:0] s0;
 logic [2:0] s1;
 logic signed [15:0] s2;
 logic signed [7:0] s3;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s0 <= '0; else if ((8'd3 * (((b >= v ? a[(i%4)*8 +: 8] : j) | (b[30:20] >>> j)) & 4'd2))) s0 <= 16'(!(&((b + b[14:13])))); else s0 <= s0 + 1;
 assign s1 = (w == (~(b) ^ (($signed(a) != j[2:0] ? c : a) ^ (w != v ? c : $signed(s0)))) ? (i * a) : 4'sd6);
 always_ff @(posedge clk) case (i[1:0]) 0: s2 <= a[(i%4)*8 +: 8]; 1: s2 <= 32'd3;  endcase
 always_comb begin s3 = '0; for (int k=0;k<8;k++) if ({v, s2[12:7]} > k*3) begin s3 = 8'(k);  end end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
