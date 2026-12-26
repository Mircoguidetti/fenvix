// n16 fn in gen block shadows
module t(input [7:0] a, output logic [7:0] g, h); function automatic [7:0] inc(input [7:0] x); return x + 2; endfunction if (1) begin : b assign g = inc(a); function automatic [7:0] inc(input [7:0] x); return x + 1; endfunction end assign h = a + 1; endmodule
