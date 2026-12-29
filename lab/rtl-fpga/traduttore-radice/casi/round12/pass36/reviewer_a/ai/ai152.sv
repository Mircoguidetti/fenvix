module ai152(input logic clk, rst_n, input logic [35:0] a, input logic signed [35:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [11:0] o0, output logic [15:0] o1, output logic [11:0] o2, output logic [12:0] o3, output logic [23:0] o4);
 logic signed [11:0] s0;
 logic signed [15:0] s1;
 logic signed [11:0] s2;
 logic [12:0] s3;
 logic [23:0] s4;
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s0 <= '0; else if ((-(12'((j[3:2] == c ? $unsigned(b) : i))) - 12'(w))) s0 <= a[27:7]; else s0 <= s0 + 1;
 assign s1 = -(12'(((a[30:20] << j) ^ ($signed(j) >> 12))));
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s2 <= '0; else if ({3{s1}}) s2 <= s0; else s2 <= s2 - (32'sd7);
 always_ff @(posedge clk) begin s3 <= v; if (($signed(s0) > 4'sd5 ? w : 8'sd0)) s3[1 +: 6] <= s2; s3[0] <= ($signed(s0) > 4'sd5 ? w : 8'sd0); end
 always_ff @(posedge clk) begin s4 <= 16'd6; if (({s1, v} - (^((s1 * $signed(s3))) + 15'({3{w}})))) s4 <= (i - (((c * i) - 12'(s2)) * ((i ^ s0) ^ (v >> j)))); end
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
