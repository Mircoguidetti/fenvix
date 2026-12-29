package ai_pkg;
  parameter int DW = 8; parameter int AW = 24;
  typedef enum logic [1:0] {OP_IDLE, OP_LOADW, OP_MAC, OP_DRAIN} op_e;
  typedef struct packed { logic vld; op_e op; logic signed [DW-1:0] data; } flit_t;
  function automatic logic signed [AW-1:0] sat_add(input logic signed [AW-1:0] a, b);
    logic signed [AW:0] s; s = a + b;
    if (s[AW] != s[AW-1]) return s[AW] ? {1'b1,{(AW-1){1'b0}}} : {1'b0,{(AW-1){1'b1}}};
    return s[AW-1:0];
  endfunction
endpackage
module pe import ai_pkg::*; (input logic clk, rst_n, input flit_t west, input logic signed [AW-1:0] north, output flit_t east, output logic signed [AW-1:0] south);
  logic signed [DW-1:0] w_q; logic signed [2*DW-1:0] prod;
  assign prod = w_q * west.data;
  always_ff @(posedge clk or negedge rst_n)
    if (!rst_n) begin w_q <= '0; east <= '0; south <= '0; end
    else begin
      east <= west;
      if (west.vld) unique case (west.op)
        OP_LOADW: begin w_q <= north[DW-1:0]; south <= AW'(signed'(w_q)); end
        OP_MAC: south <= sat_add(north, AW'(prod));
        OP_DRAIN: south <= north;
        default: ;
      endcase
    end
endmodule
module pe_array import ai_pkg::*; #(parameter int R=16, C=16) (input logic clk, rst_n, input flit_t [R-1:0] in, input logic signed [C-1:0][AW-1:0] top_in, output logic signed [C-1:0][AW-1:0] bot, output flit_t [R-1:0] out);
  flit_t h [R][C+1]; logic signed [AW-1:0] v [R+1][C];
  for (genvar r=0;r<R;r++) begin : g_r
    assign h[r][0] = in[r]; assign out[r] = h[r][C];
    for (genvar c=0;c<C;c++) begin : g_c
      pe u_pe(.clk, .rst_n, .west(h[r][c]), .north(v[r][c]), .east(h[r][c+1]), .south(v[r+1][c]));
    end
  end
  for (genvar c=0;c<C;c++) begin assign v[0][c]=top_in[c]; assign bot[c]=v[R][c]; end
endmodule
