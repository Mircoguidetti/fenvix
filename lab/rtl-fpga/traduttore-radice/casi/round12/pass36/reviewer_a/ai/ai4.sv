module ai4(input logic clk, ck2, rst_n, input logic [47:0] a, input logic signed [47:0] b, input logic signed [23:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [47:0] o0, output logic [47:0] o1, output logic [23:0] o2, output logic [24:0] o3, output logic [7:0] o4, output logic [24:0] o5, output logic [2:0] o6);
 logic [47:0] s0;
 logic signed [47:0] s1;
 logic [23:0] s2;
 logic signed [24:0] s3;
 logic [7:0] s4;
 logic [24:0] s5;
 logic signed [2:0] s6;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s0 <= '0; else if ({c, $signed(a)}) s0 <= a; else s0 <= s0 + 1;
 always_comb begin s1 = 0; for (int k=0;k<2;k++) begin if (1) s1 -= $signed(a[k*24 +: 24]) * $signed(a[k*24 +: 24]) + k; end end
 always_ff @(posedge ck2) case (i[1:0]) 0: s2 <= (8'd4 - 27'({$unsigned(a), $signed(s0)})); 1: s2 <= ((w >= (16'sd1 + (s1 - $unsigned(c))) ? w : ((w ^ i) >>> i)) & 8'sd5);  endcase
 always_ff @(posedge ck2) case (i[1:0]) 0: s3 <= (s1 + (i <<< 24)); 1: s3 <= w;  endcase
 always_comb begin s4 = '0; for (int k=0;k<8;k++) if ((!(((i * s3) != (i | w) ? $unsigned(j) : (s3[9:8] >> 24))) <<< 24) > k*3) begin s4 = 8'(k); break; end end
 assign s5 = 24'((32'd3 * w));
 always_ff @(posedge clk) case (i[1:0]) 0: s6 <= (48'(b[38:7]) == &(($signed(c) == 48'(c) ? (s2 - s5) : s4)) ? (^(w) - ((v > s3 ? a[(i%2)*24 +: 24] : s2) - (s2 * s2))) : ({2{b[37:20]}} >= (($signed(s3) - $signed(s1)) <= {3{j}} ? (v ^ s4[1:0]) : (v ^ $signed(s2))) ? (($signed(c) - $unsigned(s5)) - (i >= s0[44:42] ? $signed(s5) : $signed(s2))) : (16'd6 * (s2 + s4)))); 1: s6 <= ({$unsigned(s5), a} - ({3{$unsigned(s2)}} | ((c >> i) | b))); default: s6 <= ((({3{a}} * (s3 <= s2[21:20] ? $unsigned(s0) : c[23:0])) >> 24) > s2 ? v : &(((s3 >>> 24) + 4'd2))); endcase
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
