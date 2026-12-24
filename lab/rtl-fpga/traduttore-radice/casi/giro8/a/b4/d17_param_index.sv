module d17_param_index(input clk, input [2:0] a, output reg [7:0] q); localparam [0:63] P = 64'h0123_4567_89AB_CDEF; localparam [0:7] R = 8'h1D; always @(posedge clk) q <= P[a*8 +: 8] ^ {7'd0, R[a]};
endmodule
