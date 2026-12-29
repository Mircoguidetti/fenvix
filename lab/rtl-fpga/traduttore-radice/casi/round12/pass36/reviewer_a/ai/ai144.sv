module ai144(input logic clk, rst_n, input logic [11:0] a, input logic signed [11:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [15:0] o1, output logic [3:0] o2, output logic [15:0] o3, output logic [3:0] o4);
 logic [7:0] s0;
 logic [7:0] m0 [16];
 logic [15:0] s1;
 logic signed [3:0] s2;
 logic [15:0] s3;
 logic [15:0] m3 [4];
 logic [3:0] s4;
 always_ff @(posedge clk) if (w)  begin m0[a[3:0]] <= (w - 7'(16'sd6)); end
 always_ff @(posedge clk) if (v) s0 <= m0[4'(i)];
 assign s1 = 32'sd7;
 assign s2 = w;
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%12]) m3[a[1:0]][k*8 +: 8] <= 8'((16'sd3) >> (8*k)); end
 assign s3 = m3[b[1:0]];
 assign s4 = (s0[6:3] & s0);
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
