module ai124(input logic clk, rst_n, input logic [15:0] a, input logic signed [15:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [7:0] o1, output logic [0:0] o2, output logic [2:0] o3, output logic [31:0] o4);
 logic signed [7:0] s0;
 logic signed [7:0] s1;
 logic signed [0:0] s2;
 logic signed [2:0] s3;
 logic [31:0] s4;
 logic [31:0] m4 [8];
 always_comb begin s0 = '0; for (int k=0;k<8;k++) if ($signed(c) > k*3) begin s0 = 8'(k); break; end end
 always_comb begin s1 = '0; for (int k=0;k<8;k++) if ({a, w} > k*3) begin s1 = 8'(k);  end end
 assign s2 = ((((c * b) <<< i) == ~(s1) ? 8'd0 : {s0[7:5], v}) - 4'(a[(i%4)*4 +: 4]));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if ({i, s0}) s3 <= ((((s0[7:0] & c) ^ (w - $signed(s1))) ^ $signed(a)) << 4); else s3 <= s3 - (w);
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<4;k++) if (a[k%16]) m4[3'(j)][k*8 +: 8] <= 8'(($signed(b)) >> (8*k)); end
 always_ff @(posedge clk) if (v) s4 <= m4[3'(i)];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
