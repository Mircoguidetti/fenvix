package q14; typedef struct packed { logic [3:0] a; union packed { logic [7:0] raw; struct packed { logic [3:0] h, l; } n; } u; } t; localparam t RV = '{a: 4'h9, u: 8'h3c}; endpackage
module k14(input clk, rst_n, input q14::t d, input w, output q14::t q); always_ff @(posedge clk or negedge rst_n) if (!rst_n) q <= q14::RV; else if (w) q.u.n.h <= d.u.n.l; else q <= '{a: d.a, u: q.u}; endmodule
