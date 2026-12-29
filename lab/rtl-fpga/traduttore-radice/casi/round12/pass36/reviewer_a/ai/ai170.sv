module ai170(input logic clk, rst_n, input logic [27:0] a, input logic signed [27:0] b, input logic signed [6:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [7:0] o0, output logic [6:0] o1, output logic [7:0] o2, output logic [2:0] o3, output logic [19:0] o4, output logic [19:0] o5);
 logic [7:0] s0;
 logic signed [6:0] s1;
 logic [7:0] s2;
 logic signed [2:0] s3;
 logic [19:0] s4;
 logic signed [19:0] s5;
 assign s0 = ((w * ((j * i) - (c - v))) * ~(($signed(j) ^ (c + v))));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= '0; else if ((((($unsigned(a) - s0) < (c & v) ? {2{v}} : {2{s0}}) + (7'(i) > (j[3:1] + c) ? ($unsigned(a) ^ a[27:12]) : (s0 * i))) ^ a)) s1 <= w; else s1 <= 8'd1;
 assign s2 = (s0 - $unsigned(c));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if ((((7'($signed(c)) ^ s2) * 16'd1) * ((8'd7 * (s0[4:0] | s0)) & ((a - i) < ($signed(s0) >= s2[3:2] ? s2 : a) ? (j & i) : (c & v))))) s3 <= ({2{$unsigned(s1)}} + a[(i%4)*7 +: 7]); else s3 <= ((s1 * ($signed(s0) - s0[2:1])) * c);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s4 <= '0; else if ((10'($signed(j)) >>> i)) s4 <= {3{s0}}; else s4 <= s4 - (((((v & s0) != s0 ? 32'd6 : (a[27:4] * $unsigned(s2))) & {2{b}}) << 7));
 always_ff @(posedge clk) case (i[1:0]) 0: s5 <= s4; 1: s5 <= w; default: s5 <= v; endcase
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4; assign o5 = s5;
endmodule
