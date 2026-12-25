//C clk=2
module g_bit_732000041(input clk, input signed [0:0] v0, input signed [31:0] v2, input [62:0] v3, output logic [39:0] o0, output logic [30:0] o1, output logic [0:0] o2, output logic [0:0] o3);
 wire [0:0] t0 = (v2[16:15] == 2'h2);
 wire [0:0] t1 = v3[13];
 wire [0:0] t2 = v2[26];
 wire [0:0] t3 = !v2[28];
 wire [0:0] t4 = t2;
 wire [0:0] t5 = ~v0[0];
 assign o0 = 40'(v3 >> 7);
 assign o1 = (({21'(v2), 10'(v0)} | 31'h508d0230) ^ ({31{t4}} | (31'(v2 >> 3) | 31'(v3 >> 38))));
 assign o2 = (&(v2 | 32'h96ed09aa));
 always_ff @(posedge clk) o3 <= v0[0];
endmodule
