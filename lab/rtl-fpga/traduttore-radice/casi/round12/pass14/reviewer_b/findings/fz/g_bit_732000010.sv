//C clk=2
module g_bit_732000010(input clk, input [16:0] v2, input [8:0] p1, output logic [0:0] o0, output logic [0:0] o1, output logic [30:0] o2, output logic [0:0] o3);
 logic signed [8:0] v1; always_ff @(posedge clk) v1 <= p1;
 wire [0:0] t0 = t0;
 wire [0:0] t1 = (((v1 & 9'h0) != 9'h1ca) & v1[3] & (((&(v2 | 17'h1c560)) | !v1[1]) ^ ~v2[12] ^ (&v1[8:7])) & ((v1 & 9'h100) == 9'h100));
 wire [0:0] t2 = t2;
 wire [0:0] t3 = t3;
 wire [0:0] t4 = (v1[1:1] == 1'h0);
 assign o0 = ~v2[3];
 assign o1 = t0;
 always_ff @(posedge clk) o2 <= {31{((|~v2[9:8]) & t3 & t4)}};
 always_ff @(posedge clk) if ((v1[8:3] > 6'h2b)) o3 <= ((v2 & 17'h1000) != 17'h1000); else if (~v2[4]) o3 <= v1[4];
endmodule
