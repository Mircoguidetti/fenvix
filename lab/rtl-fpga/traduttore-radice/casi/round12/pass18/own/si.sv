module si(input clk, input [1:0] i, output [6:0] y0, y1, y2, output [30:0] z1, z2, z3, output [3:0] w, input we, input [6:0] d);
  typedef struct { bit [6:0] m_arr[3:1] = '{7'h11, 7'h22, 7'h33}; bit [30:0] m_rev[1:3] = '{31'h1, 31'h2, 31'h3}; bit [3:0] m_dflt[3] = '{default: 4'h9}; } a_t;
  a_t a; always @(posedge clk) if (we && i != 0) a.m_arr[i] <= d;
  assign {y0, y1, y2, z1, z2, z3, w} = {a.m_arr[1], a.m_arr[2], a.m_arr[3], a.m_rev[1], a.m_rev[2], a.m_rev[3], a.m_dflt[2]};
endmodule
