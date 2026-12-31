
module fn_void_glob (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
logic [15:0] p, q; function void st(input logic [15:0] x); p = x; q = ~x; endfunction always_comb begin st(d); if (v) st(e); end assign y = p ^ (q >> a);
endmodule
