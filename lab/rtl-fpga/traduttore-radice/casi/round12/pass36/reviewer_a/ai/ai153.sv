module ai153(input logic clk, rst_n, input logic [7:0] a, input logic signed [7:0] b, input logic signed [3:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [15:0] o0, output logic [4:0] o1, output logic [31:0] o2, output logic [0:0] o3, output logic [15:0] o4, output logic [2:0] o5);
 logic [15:0] s0;
 logic [15:0] m0 [6];
 logic [4:0] s1;
 logic [31:0] s2;
 logic [31:0] m2 [4];
 logic signed [0:0] s3;
 logic signed [15:0] s4;
 logic [2:0] s5;
 always_ff @(posedge clk) if (w) if (32'(a[2:0]) < 6) begin m0[a[2:0]] <= {s0, i}; end
 assign s0 = m0[3'(i)];
 always_ff @(negedge clk) case (i[1:0]) 0: s1 <= (((8'd4 >>> 2) + ^((c[2:1] >>> j))) >> 4); 1: s1 <= $signed(j); default: s1 <= ({2{$signed(j)}} - ((7'(s0) >= 16'd6 ? ($unsigned(c) + a) : w) - {w, s0})); endcase
 always_ff @(posedge clk) if (w)  begin m2[a[1:0]] <= s0; end
 assign s2 = m2[2'(i)];
 assign s3 = 8'd3;
 always_comb begin s4 = 0; for (int k=0;k<2;k++) begin if (v) s4 += $signed(a[k*4 +: 4]) * $signed(b[k*4 +: 4]); end end
 assign s5 = 32'sd1;
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
