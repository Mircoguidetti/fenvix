module ai173(input logic clk, rst_n, input logic [47:0] a, input logic signed [47:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [23:0] o0, output logic [23:0] o1, output logic [15:0] o2, output logic [7:0] o3, output logic [15:0] o4, output logic [23:0] o5, output logic [7:0] o6, output logic [0:0] o7);
 logic [23:0] s0;
 logic signed [23:0] s1;
 logic signed [15:0] s2;
 logic [7:0] s3;
 logic [7:0] m3 [16];
 logic [15:0] s4;
 logic [15:0] m4 [4];
 logic signed [23:0] s5;
 logic [7:0] s6;
 logic [7:0] m6 [8];
 logic [0:0] s7;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s0 <= '0; else if ($unsigned(c)) s0 <= -((((v * v) != j[3:0] ? {3{i}} : (c + b)) - i)); else s0 <= w;
 always_comb begin s1 = 0; for (int k=0;k<4;k++) begin if (v) s1 -= $signed(b[k*12 +: 12]) * $signed(b[k*12 +: 12]) + k; end end
 always_ff @(posedge clk) case (i[1:0]) 0: s2 <= (w <= (15'(32'd4) - {$unsigned(b), c}) ? (((s1 - a) * b[(i%4)*12 +: 12]) - s1) : c); 1: s2 <= (24'(i) + 4'd6); default: s2 <= (4'd3 | 16'd4); endcase
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<1;k++) if (a[k%48]) m3[a[3:0]][k*8 +: 8] <= 8'((((4'd4 & -(b[(i%4)*12 +: 12])) ^ 24'(s0))) >> (8*k)); end
 always_ff @(posedge clk) if (v) s3 <= m3[b[3:0]];
 always_ff @(posedge clk) if (w)  begin m4[a[1:0]] <= (~(s0[7:6]) * s0); end
 always_ff @(posedge clk) if (v) s4 <= m4[b[1:0]];
 always_comb begin s5 = 0; for (int k=0;k<4;k++) begin if (v) s5 -= $signed(b[k*12 +: 12]) * $signed(b[k*12 +: 12]) >>> i; end end
 always_ff @(posedge clk) if (w)  begin m6[3'(j)] <= 8'd5; end
 always_ff @(posedge clk) if (v) s6 <= m6[3'(i)];
 always_ff @(posedge clk) begin s7 <= (s4[2:1] < (8'd6 & (($signed(s2) | s5) - c)) ? ((j <<< 12) + (-(s0) < $signed(s5) ? a[11:0] : 8'd0)) : b[(i%4)*12 +: 12]); if (($unsigned(s4) + 32'd0)) s7 <= $signed(s5); end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5; assign o6 = s6; assign o7 = s7;
endmodule
