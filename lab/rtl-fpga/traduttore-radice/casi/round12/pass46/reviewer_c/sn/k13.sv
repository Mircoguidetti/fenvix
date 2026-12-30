module k13(input clk, input [7:0] d, input [4:0] n, output logic [7:0] q); // parameter delay line, one process, unpacked
parameter L = 20; logic [7:0] p [L+1]; always_comb p[0] = d; always_ff @(posedge clk) for (int i = 0; i < L; i++) p[i+1] <= p[i]; assign q = p[L]; endmodule
