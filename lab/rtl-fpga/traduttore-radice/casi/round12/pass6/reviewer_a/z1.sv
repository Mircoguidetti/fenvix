module t(input clk, input [7:0] a, output logic [7:0] y);
 logic [3:0][7:0] sh; function automatic logic [7:0] s(input int i); return i == 3 ? sh[3] : sh[i] ^ s(i+1); endfunction
 always_ff @(posedge clk) begin sh <= {sh[2:0], a}; y <= s(0); end
endmodule
