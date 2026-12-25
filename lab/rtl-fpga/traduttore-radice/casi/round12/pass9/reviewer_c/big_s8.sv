module s8(input clk, rst_n, input [15:0] be, input we, input [11:0] a, input [127:0] d, output logic [127:0] q, output logic [1023:0] rot, input [9:0] s, input [31:0] x, output logic [4095:0] sr);
 logic [127:0] m[4096]; always_ff @(posedge clk) begin if (we) for (int i=0;i<16;i++) if (be[i]) m[a][8*i+:8] <= d[8*i+:8]; q <= m[a]; end
 always_ff @(posedge clk) rot <= {rot[991:0], x} ^ (rot << s) ^ (rot >> (10'd0 - s)); always_ff @(posedge clk or negedge rst_n) if (!rst_n) sr <= 0; else sr <= {sr[4063:0], x};
endmodule
