module a1(input clk, input rst_n, input we, input [1:0] wa, ra, input [7:0] d, output [7:0] q);
 logic [7:0] m [4]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<4;i++) m[i] <= 0; else if (we) m[wa] <= d; assign q = m[ra];
endmodule
module a2(input clk, input rst_n, input we, input [4:0] wa, ra, input [7:0] d, output logic [7:0] q);
 logic [7:0] m [32]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) for (int i=0;i<32;i++) m[i] <= 8'(i); else if (we) m[wa] <= d; always_ff @(posedge clk) q <= m[ra];
endmodule
module a3(input clk, input rst, input we, input [8:0] wa, ra, input [7:0] d, output logic [7:0] q);
 logic [7:0] m [512]; always_ff @(posedge clk or posedge rst) if (rst) for (int i=0;i<512;i++) m[i] <= 0; else if (we) m[wa] <= d; assign q = m[ra];
endmodule
module a4(input clk, input rst_n, input we, input [4:0] wa, ra, input [7:0] d, output logic [7:0] q);
 logic [7:0] m [32]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '{default:'0}; else if (we) m[wa] <= d; assign q = m[ra];
endmodule
module a5(input clk, input clk2, input rst_n, input we, input [4:0] wa, ra, input [7:0] d, output logic [7:0] q);
 logic [7:0] m [32]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) m <= '{default:'0}; else if (we) m[wa] <= d; always_ff @(posedge clk2) q <= m[ra];
endmodule
