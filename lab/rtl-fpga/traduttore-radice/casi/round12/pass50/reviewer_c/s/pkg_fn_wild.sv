package pq; parameter W = 16; typedef logic [W-1:0] w_t; function automatic w_t rol(w_t x, int n); return (x << n) | (x >> (W - n)); endfunction endpackage
module pkg_fn_wild (input logic clk, rst_n, v, input logic [2:0] a, b, input logic [15:0] d, e, output logic [15:0] y);
import pq::*; w_t t; always_comb t = rol(d, 3) ^ pq::rol(e, int'(a)); assign y = t;
endmodule
