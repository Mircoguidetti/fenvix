module lzc #(parameter int unsigned WIDTH = 2, parameter bit MODE = 1'b0, parameter int unsigned CW = WIDTH > 1 ? $clog2(WIDTH) : 1)(
  input logic [WIDTH-1:0] in_i, output logic [CW-1:0] cnt_o, output logic empty_o);
  if (WIDTH == 1) begin : g1
    assign cnt_o[0] = !in_i[0]; assign empty_o = !in_i[0];
  end else begin : g_lzc
    localparam int unsigned NL = $clog2(WIDTH);
    logic [WIDTH-1:0][NL-1:0] index_lut;
    logic [2**NL-1:0] sel_nodes;
    logic [2**NL-1:0][NL-1:0] index_nodes;
    logic [WIDTH-1:0] in_tmp;
    always_comb begin : flip
      for (int unsigned i = 0; i < WIDTH; i++) in_tmp[i] = MODE ? in_i[WIDTH-1-i] : in_i[i];
    end
    for (genvar j = 0; unsigned'(j) < WIDTH; j++) begin : g_l assign index_lut[j] = (NL)'(unsigned'(j)); end
    for (genvar level = 0; unsigned'(level) < NL; level++) begin : g_levels
      if (unsigned'(level) == NL - 1) begin : g_last
        for (genvar k = 0; k < 2**level; k++) begin : gl
          if (unsigned'(k) * 2 < WIDTH - 1) begin : a
            assign sel_nodes[2**level-1+k] = in_tmp[k*2] | in_tmp[k*2+1];
            assign index_nodes[2**level-1+k] = (in_tmp[k*2] == 1'b1) ? index_lut[k*2] : index_lut[k*2+1];
          end
          if (unsigned'(k) * 2 == WIDTH - 1) begin : b
            assign sel_nodes[2**level-1+k] = in_tmp[k*2];
            assign index_nodes[2**level-1+k] = index_lut[k*2];
          end
          if (unsigned'(k) * 2 > WIDTH - 1) begin : c
            assign sel_nodes[2**level-1+k] = 1'b0;
            assign index_nodes[2**level-1+k] = '0;
          end
        end
      end else begin : g_n
        for (genvar l = 0; l < 2**level; l++) begin : gl
          assign sel_nodes[2**level-1+l] = sel_nodes[2**(level+1)-1+l*2] | sel_nodes[2**(level+1)-1+l*2+1];
          assign index_nodes[2**level-1+l] = (sel_nodes[2**(level+1)-1+l*2] == 1'b1) ? index_nodes[2**(level+1)-1+l*2] : index_nodes[2**(level+1)-1+l*2+1];
        end
      end
    end
    assign cnt_o = NL > 0 ? index_nodes[0] : '0;
    assign empty_o = NL > 0 ? ~sel_nodes[0] : ~(|in_i);
  end
endmodule
module t #(parameter int W = 28)(input logic [W-1:0] a, input logic [3:0] x, output logic [4:0] c, output logic e, output logic [3:0] z); lzc #(.WIDTH(W), .MODE(1'b1)) u(.in_i(a), .cnt_o(c), .empty_o(e)); assign z = ~x; endmodule
