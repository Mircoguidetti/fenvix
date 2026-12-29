module ai104(input logic clk, rst_n, input logic [23:0] a, input logic signed [23:0] b, input logic signed [11:0] c, input logic [2:0] i, input logic [4:0] j, input logic v, w, output logic [0:0] o0, output logic [11:0] o1, output logic [2:0] o2, output logic [23:0] o3, output logic [11:0] o4);
 logic [0:0] s0;
 logic [11:0] s1;
 logic [2:0] s2;
 logic [23:0] s3;
 logic [11:0] s4;
 always_ff @(posedge clk) begin s0 <= $signed(b); if (a[15:10]) s0 <= b; end
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s1 <= '0; else if ((s0 - c)) s1 <= ((((s0 * a) >>> j) << 12) ^ 24'(((b - s0) >> j))); else s1 <= {2{s0}};
 always_ff @(negedge clk) case (i[1:0]) 0: s2 <= (({s0, w} + !({s1[9:0], a})) + s0); 1: s2 <= i; default: s2 <= ({s0, b[7:5]} + ({c, s1} - i)); endcase
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) s3 <= '0; else if (s0) s3 <= 24'(s0); else s3 <= s3 + 1;
 assign s4 = (s1 - ({s2, j} ^ {s0, w}));
 assign o0 = s0; assign o1 = s1; assign o2 = s2; assign o3 = s3; assign o4 = s4;
endmodule
