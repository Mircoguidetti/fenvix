module ai142(input logic clk, rst_n, input logic [47:0] a, input logic signed [47:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [2:0] o0, output logic [11:0] o1, output logic [7:0] o2, output logic [0:0] o3, output logic [7:0] o4, output logic [0:0] o5, output logic [15:0] o6);
 logic signed [2:0] s0;
 logic signed [11:0] s1;
 logic [7:0] s2;
 logic [7:0] m2 [8];
 logic [0:0] s3;
 logic [7:0] s4;
 logic [0:0] s5;
 logic signed [15:0] s6;
 assign s0 = 16'd0;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= '0; else if ((15'(16'sd2) < (24'({2{c}}) + ((w + s0) + (a >>> i))) ? ((&(c) - (a[44:14] & $unsigned(j))) << 2) : 4'd6)) s1 <= s0; else s1 <= s1 - ((15'(((s0 - a[(i%4)*12 +: 12]) + (v < $signed(j) ? a[(i%4)*12 +: 12] : v))) ^ -(($unsigned(a) & 16'sd0))));
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<1;k++) if (a[k%48]) m2[a[2:0]][k*8 +: 8] <= 8'(({b, c}) >> (8*k)); end
 always_ff @(posedge clk) if (v) s2 <= m2[b[2:0]];
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if ({3{v}}) s3 <= {3{j[1:0]}}; else s3 <= -(($unsigned(s1) * (($signed(s2) <= s0 ? w : $unsigned(s1)) + {s1[8:4], w})));
 always_comb begin s4 = '0; for (int k=0;k<8;k++) if (32'sd7 > k*3) begin s4 = 8'(k);  end end
 assign s5 = (s1 < (16'd3 + (j - (s1 != s3 ? s3 : s3))) ? 4'd1 : (s1 <= s4[5:5] ? s0 : ((c | w) - (s1 >>> i))));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s6 <= '0; else if ({s4, s3}) s6 <= -((-(s5) * (s3 * (i * s4)))); else s6 <= s6 - (16'sd7);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
