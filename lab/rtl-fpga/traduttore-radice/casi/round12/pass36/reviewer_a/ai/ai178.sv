module ai178(input logic clk, rst_n, input logic [31:0] a, input logic signed [31:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [2:0] o3, output logic [15:0] o4);
 logic [15:0] s0;
 logic [15:0] m0 [16];
 logic [7:0] s1;
 logic signed [7:0] s2;
 logic [2:0] s3;
 logic signed [15:0] s4;
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%32]) m0[a[3:0]][k*8 +: 8] <= 8'(($signed(s0)) >> (8*k)); end
 always_ff @(posedge clk) if (v) s0 <= m0[4'(i)];
 always_comb begin s1 = '0; for (int k=0;k<8;k++) if ((8'(({s0, $signed(c)} - 32'sd0)) * ({3{b}} * b[31:14])) > k*3) begin s1 = 8'(k);  end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s2 <= '0; else if (11'((((w >= $unsigned(s0) ? c : $signed(s0)) * (v | a)) + ($unsigned(a) >= 11'(a) ? {2{s0[13:13]}} : 8'd3)))) s2 <= v; else s2 <= s2 - (!((c * (8'd4 + {3{s0[12:10]}}))));
 assign s3 = 8'sd5;
 always_ff @(posedge clk) begin s4 <= s3; if ((((($signed(b) <<< j) ^ s3) - ((c + j) != (j * s3) ? (s0[13:8] + s3) : s2)) > {3{i}} ? 8'sd7 : 8'($unsigned(s1)))) s4 <= 8'd3; end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
