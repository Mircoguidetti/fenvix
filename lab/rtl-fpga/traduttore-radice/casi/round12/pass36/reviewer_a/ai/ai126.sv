module ai126(input logic clk, rst_n, input logic [35:0] a, input logic signed [35:0] b, input logic signed [8:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [8:0] o0, output logic [8:0] o1, output logic [0:0] o2, output logic [9:0] o3, output logic [17:0] o4, output logic [8:0] o5, output logic [31:0] o6);
 logic [8:0] s0;
 logic signed [8:0] s1;
 logic signed [0:0] s2;
 logic signed [9:0] s3;
 logic signed [17:0] s4;
 logic signed [8:0] s5;
 logic [31:0] s6;
 logic [31:0] m6 [8];
 assign s0 = i;
 always_ff @(posedge clk) begin s1 <= (8'd3 >= ((($unsigned(s0) != c ? w : i) & (c[7:1] != v ? c : v)) + (4'd0 >= ($signed(c) >>> i) ? (b >= $signed(b) ? w : $signed(c)) : (i - v))) ? (((w - i) == (v + b) ? (b * b) : 16'd5) >>> i) : i); if (-(((s0 != {2{v}} ? i : (s0 + c)) + 8'sd4))) s1 <= {w, s0}; end
 assign s2 = (v + 12'((w * ($signed(s1) <<< j))));
 always_ff @(posedge clk) case (i[1:0]) 0: s3 <= 16'sd7; 1: s3 <= {s2, s0}; default: s3 <= (s2 + 16'sd2); endcase
 always_comb begin s4 = 0; for (int k=0;k<4;k++) begin if (1) s4 -= $signed(b[k*9 +: 9]) * $unsigned(b[k*9 +: 9]) >>> i; end end
 always_ff @(posedge clk) begin s5 <= (v | ((16'sd1 != (w != s2 ? s3 : w) ? 18'($signed(s1)) : 18'($signed(c))) <<< 2)); if (((({3{s2}} < {3{s2}} ? (b != $signed(s4) ? c : s2) : (a & s0)) + ((s1 - s4) - {2{s4}})) - 4'd5)) s5 <= v; end
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<4;k++) if (a[k%36]) m6[a[2:0]][k*8 +: 8] <= 8'(((((32'sd2 << 2) & i) ^ (((s3 & a[(i%4)*9 +: 9]) * s0[4:0]) + (($unsigned(s6) - s2) * {3{w}})))) >> (8*k)); end
 assign s6 = m6[3'(i)];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6;
endmodule
