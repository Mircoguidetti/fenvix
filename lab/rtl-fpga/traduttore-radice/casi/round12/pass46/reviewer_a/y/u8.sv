module u8(input clk, input [7:0] y, output logic [7:0] q);
 function automatic logic [7:0] f(input [7:0] y); typedef enum {A, B, C} e_t; e_t e; f = 0; for (e = e.first(); e != C; e = e.next()) f[e ^ 1] = y[e]; endfunction
 always_ff @(posedge clk) q <= f(y);
endmodule
