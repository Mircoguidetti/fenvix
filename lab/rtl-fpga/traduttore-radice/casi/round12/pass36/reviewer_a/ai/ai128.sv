module ai128(input logic clk, rst_n, input logic [15:0] a, input logic signed [15:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [2:0] o0, output logic [7:0] o1, output logic [7:0] o2, output logic [15:0] o3, output logic [7:0] o4, output logic [8:0] o5, output logic [7:0] o6, output logic [8:0] o7);
 logic [2:0] s0;
 logic [7:0] s1;
 logic [7:0] s2;
 logic [15:0] s3;
 logic [7:0] s4;
 logic signed [8:0] s5;
 logic [7:0] s6;
 logic signed [8:0] s7;
 always_ff @(negedge clk) case (i[1:0]) 0: s0 <= ({3{v}} * ((w != (i << 8) ? (c | $unsigned(b)) : {b[2:1], j}) - ((j + i) >= i ? {3{w}} : ($signed(b) >= a ? j : a)))); 1: s0 <= w;  endcase
 always_ff @(posedge clk) begin s1 <= a[(i%2)*8 +: 8]; if (((8'sd1 >> j) * $unsigned(j))) s1 <= (((s0 * ($signed(j) + b[(i%2)*8 +: 8])) + (-(b[(i%2)*8 +: 8]) - (w ^ s0))) < v ? ^((c == (c + v) ? i : {3{s0}})) : 32'd0); end
 always_comb begin s2 = '0; for (int k=0;k<8;k++) if (((16'd4 * ((s1 * i) - (v <= i ? s0 : $signed(a)))) - 32'sd5) > k*3) begin s2 = 8'(k);  end end
 always_ff @(posedge clk) begin s3 <= (((s1 * (s0 > s2[4:0] ? s0 : s2[5:5])) - (8'($unsigned(c)) * $signed(s2))) * i); if (i) s3 <= (j - (8'({s1, s2}) > s0 ? v : (($signed(s2) ^ w) >= !(w) ? (s0 - i) : 16'($signed(s1))))); end
 always_comb begin s4 = '0; for (int k=0;k<8;k++) if ((($unsigned(s3) >>> 8) + v) > k*3) begin s4 = 8'(k);  end end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s5 <= '0; else if (((8'sd0 <= 8'(|($signed(s2))) ? (32'd2 * (a - b[14:12])) : ((j[3:1] + $signed(j)) * (v + s3))) + (|({i, s0}) - {j[1:0], c}))) s5 <= {2{s4}}; else s5 <= s5 - (s2);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s6 <= '0; else if (i) s6 <= 16'sd0; else s6 <= s6 - (16'd5);
 assign s7 = 8'd0;
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
