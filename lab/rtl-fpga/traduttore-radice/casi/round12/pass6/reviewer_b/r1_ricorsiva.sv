module r1_ricorsiva(input clk, input [2:0] a, input [7:0] b, output logic [7:0] y, z);
 logic [7:0] k [4]; initial begin k[0] = 7; k[1] = 9; k[2] = 33; k[3] = 4; end function automatic logic [7:0] fr(input logic [2:0] n); fr = k[n[1:0]]; if (n != 0) fr = fr(n-3'd1) + 8'(n); endfunction
 always_ff @(posedge clk) y <= b; always_comb z = fr(3'd4) ;
endmodule
