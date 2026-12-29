module ai166(input logic clk, ck2, rst_n, input logic [31:0] a, input logic signed [31:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [15:0] o1, output logic [15:0] o2, output logic [7:0] o3, output logic [7:0] o4, output logic [7:0] o5, output logic [8:0] o6);
 logic [7:0] s0;
 logic [15:0] s1;
 logic [15:0] m1 [4];
 logic [15:0] s2;
 logic signed [7:0] s3;
 logic [7:0] s4;
 logic signed [7:0] s5;
 logic signed [8:0] s6;
 assign s0 = {i, c};
 always_ff @(posedge clk) if (w)  begin m1[2'(j)] <= c; end
 always_ff @(posedge clk) if (v) s1 <= m1[b[1:0]];
 assign s2 = (8'sd7 * 8'(32'd2));
 always_comb begin s3 = '0; for (int k=0;k<8;k++) if (~((s0[6:0] <= (11'(w) ^ 8'd7) ? ($signed(a) << 8) : (w & 4'sd3))) > k*3) begin s3 = 8'(k);  end end
 assign s4 = b;
 always_comb begin s5 = '0; for (int k=0;k<8;k++) if ((i << i) > k*3) begin s5 = 8'(k);  end end
 assign s6 = ((((s0 + b[(i%4)*8 +: 8]) >= (b == s1 ? s0 : s1) ? (c | $signed(b)) : {3{w}}) - -({3{s4}})) & (8'sd0 == -((s3 * c)) ? {j, $signed(s3)} : (($signed(a) * j) & s5)));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
