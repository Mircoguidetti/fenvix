module ai138(input logic clk, ck2, rst_n, input logic [35:0] a, input logic signed [35:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [12:0] o0, output logic [7:0] o1, output logic [2:0] o2, output logic [15:0] o3, output logic [11:0] o4, output logic [7:0] o5);
 logic [12:0] s0;
 logic [7:0] s1;
 logic [7:0] m1 [4];
 logic [2:0] s2;
 logic [15:0] s3;
 logic [15:0] m3 [4];
 logic signed [11:0] s4;
 logic [7:0] s5;
 logic [7:0] m5 [4];
 assign s0 = -(w);
 always_ff @(posedge ck2) if (w)  begin for (int k=0;k<1;k++) if (a[k%36]) m1[a[1:0]][k*8 +: 8] <= 8'((i) >> (8*k)); end
 always_ff @(posedge ck2) if (v) s1 <= m1[2'(i)];
 always_ff @(posedge ck2) begin s2 <= 8'd6; if (((4'd0 ^ ($signed(j) + v)) >> i)) s2 <= ((4'd0 <<< i) >>> i); end
 always_ff @(posedge clk) if (w)  begin for (int k=0;k<2;k++) if (a[k%36]) m3[a[1:0]][k*8 +: 8] <= 8'((((32'd6 | (($signed(s0) + i) & (i - $signed(s1)))) * {3{c}})) >> (8*k)); end
 always_ff @(posedge clk) if (v) s3 <= m3[b[1:0]];
 always_ff @(posedge ck2) begin s4 <= (((s3[12:6] - v) <<< j) + (((b[16:10] <<< j) & j) + ({2{s3}} <= (v * s1) ? (b * v) : ^(s3[9:9])))); if ({3{v}}) s4 <= w; end
 always_ff @(posedge clk) if (w)  begin m5[2'(j)] <= $unsigned(s1); end
 always_ff @(posedge clk) if (v) s5 <= m5[b[1:0]];
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
