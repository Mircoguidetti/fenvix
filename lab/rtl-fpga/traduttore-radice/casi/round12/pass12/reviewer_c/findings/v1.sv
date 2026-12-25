module v1_s(input clk, input [7:0] m, n, input [2:0] s, output logic [31:0] q); always_ff @(posedge clk) q <= (~{31'd0, m != n}) >> s; endmodule
module v1(input [7:0] m, n, input [2:0] s, output logic [31:0] a, input clk, input run, input [63:0] data, output reg [63:0] q);
  integer i;   // Game of life on a torus of 8 x 8, one loop
  always @(posedge clk)
    if (run) for (i = 0; i < 64; i = i + 1)
        q[i] <= (({3'b0,q[((i/8+7)%8)*8+(i%8+7)%8]} + q[((i/8+7)%8)*8+i%8] + q[((i/8+7)%8)*8+(i%8+1)%8] + q[(i/8)*8+(i%8+7)%8] + q[(i/8)*8+(i%8+1)%8] + q[((i/8+1)%8)*8+(i%8+7)%8] + q[((i/8+1)%8)*8+i%8] + q[((i/8+1)%8)*8+(i%8+1)%8]) == 3) | (~q[i] & (({3'b0,q[((i/8+7)%8)*8+(i%8+7)%8]} + q[((i/8+7)%8)*8+i%8] + q[((i/8+7)%8)*8+(i%8+1)%8] + q[(i/8)*8+(i%8+7)%8] + q[(i/8)*8+(i%8+1)%8] + q[((i/8+1)%8)*8+(i%8+7)%8] + q[((i/8+1)%8)*8+i%8] + q[((i/8+1)%8)*8+(i%8+1)%8]) == 6)) | (q[i] & (({3'b0,q[((i/8+7)%8)*8+(i%8+7)%8]} + q[((i/8+7)%8)*8+i%8] + q[((i/8+7)%8)*8+(i%8+1)%8] + q[(i/8)*8+(i%8+7)%8] + q[(i/8)*8+(i%8+1)%8] + q[((i/8+1)%8)*8+(i%8+7)%8] + q[((i/8+1)%8)*8+i%8] + q[((i/8+1)%8)*8+(i%8+1)%8]) == 2));
    else q <= data;
  v1_s u(.clk, .m, .n, .s, .q(a));
endmodule
