module t #(parameter type T = logic [15:0], parameter int unsigned POLY='h1021)(input clk, rst, en, input [7:0] d, output T crc, output logic [3:0] ones, output logic par);
 function automatic T step(T c, logic [7:0] x); T r; r = c; for (int i=7;i>=0;i--) begin logic fb; fb = r[$bits(T)-1]^x[i]; r = {r[$bits(T)-2:0],1'b0}; if (fb) r ^= T'(POLY); end return r; endfunction
 always_ff @(posedge clk) if (rst) crc <= '1; else if (en) crc <= step(crc, {<<{d}});
 always_comb begin ones = $countones(d); par = ^{crc,d}; end
endmodule
