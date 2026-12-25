module iw_struct_comb(input clk, input we, input [1:0] a, input [7:0] d, input [47:0] k, output logic [95:0] q);
  typedef struct packed {logic [47:0] tag; logic [31:0] len; logic [15:0] id;} p_t; p_t p;
  logic [7:0] m [0:3]; always_ff @(posedge clk) if (we) m[a] <= d;
  always_comb begin p.tag = k; p.len = 32'(m[0]) - 32'(m[1]); p.id = 16'h7; end
  assign q = p;
endmodule
