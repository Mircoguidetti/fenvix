module t(input clk, input rst, input en, input [7:0] a, output logic [3:0] n, output logic [7:0] r);
 function automatic logic [3:0] ones(input int lo, input int hi); if (lo == hi) return {3'b0, r[lo]}; return ones(lo, (lo+hi)/2) + ones((lo+hi)/2+1, hi); endfunction
 always_ff @(posedge clk) if (rst) begin r <= 0; n <= 0; end else if (en) begin n <= ones(0, 7); r <= r ^ a; end
endmodule
