module ai122(input logic clk, rst_n, input logic [27:0] a, input logic signed [27:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [15:0] o1, output logic [7:0] o2, output logic [7:0] o3);
 logic [7:0] s0;
 logic [7:0] m0 [16];
 logic signed [15:0] s1;
 logic [7:0] s2;
 logic signed [7:0] s3;
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<1;k++) if (a[k%28]) m0[4'(j)][k*8 +: 8] <= 8'((((32'd2 <= 32'sd6 ? {b, s0[7:4]} : 14'(10'(v))) * (((a - j) & i) <<< i))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s0 <= m0[4'(i)];
 always_comb begin s1 = 0; for (int k=0;k<4;k++) begin if (v) s1 ^= $signed(a[k*7 +: 7]) * $signed(b[k*7 +: 7]) >>> i; end end
 always_comb begin s2 = '0; for (int k=0;k<8;k++) if (({j, $signed(s0)} >> 7) > k*3) begin s2 = 8'(k);  end end
 assign s3 = $signed(c);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3;
endmodule
