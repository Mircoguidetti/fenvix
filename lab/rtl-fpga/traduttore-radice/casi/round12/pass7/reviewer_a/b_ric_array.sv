module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [7:0] sh [4];
 function automatic logic [7:0] s(input int i, input [7:0] v); return i == 0 ? v : s(i-1, v + sh[1] + (sh[3] ^ sh[2])); endfunction
 always_ff @(posedge clk) begin sh[0] <= a; sh[1] <= sh[0]; sh[2] <= sh[1]; sh[3] <= sh[2]; y <= s(2, sh[0]); end
endmodule
