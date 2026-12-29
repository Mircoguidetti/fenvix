module ai149(input logic clk, ck2, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [7:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [0:0] o0, output logic [15:0] o1, output logic [0:0] o2, output logic [0:0] o3, output logic [15:0] o4);
 logic signed [0:0] s0;
 logic [15:0] s1;
 logic [0:0] s2;
 logic signed [0:0] s3;
 logic signed [15:0] s4;
 assign s0 = b[12:12];
 assign s1 = (b + ((16'd2 * 16'd3) ^ v));
 assign s2 = ((((c - j[2:2]) * {a, s0}) + $signed(s1)) >> i);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if (16'sd4) s3 <= 32'sd1; else s3 <= ((~(s2) != (s2 | s1) ? 32'sd0 : 16'(16'(v))) + c);
 assign s4 = (((i > (i >> 2) ? (s0 + s1) : ($signed(a) <<< i)) == ((v <= j ? s3 : j) ^ !(s2)) ? b[21:18] : 8'd2) | (((s0 >> 2) + (v | s2)) | c));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
