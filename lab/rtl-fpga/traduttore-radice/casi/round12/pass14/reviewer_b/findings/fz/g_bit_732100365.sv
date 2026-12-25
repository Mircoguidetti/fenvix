//C clk=2
module g_bit_732100365(input clk, input [7:0] p0, input signed [30:0] v2, input [14:0] p1, input [63:0] v3, output logic [63:0] o0, output logic [69:0] o1, output logic [0:0] o2, output logic [0:0] o3);
 logic [7:0] v0; always_ff @(posedge clk) v0 <= p0;
 logic signed [14:0] v1; always_ff @(posedge clk) if (p1[0]) v1 <= {p1[14:1], ^v1}; else v1 <= v1 << 1;
 wire [0:0] t0 = (^~v3[54:48]);
 wire [31:0] t1 = ((v2[27:3] != 25'h1ffffff) ? ({32{((v2 & 31'h40044050) == 31'h40044050)}} & (32'(v2 >> 29) & 32'(v2 >> 9))) : {32{v2[1]}});
 wire [16:0] t2 = (t1[22] ? ((v0[6] ? 17'(v3 >> 56) : 17'(v1 >> 6)) & 17'(v3)) : ((17'(v3) | 17'h18b75) & 17'h19356));
 wire [1:0] t3 = (((2'(v2) ^ 2'h1) | (2'(v2 >> 0) & 2'h3)) ^ 2'h0);
 wire [0:0] t4 = 1'((v3 >> 34) & 1);
 always_ff @(posedge clk) if (((v0 & 8'h0) == 8'h0)) o0 <= 64'(v3); else if (~v3[30]) o0 <= ~((64'(v0 >> 7) | 64'hbff214f739cae4aa));
 always_ff @(posedge clk) o1 <= 70'(v3);
 always_ff @(posedge clk) if (((v2 & 31'h40000000) == 31'h414a0165)) o2 <= (v0[6:4] != 3'h0); else if ((v0[4:2] == 3'h6)) o2 <= !v0[3];
 assign o3 = t3[0];
endmodule
