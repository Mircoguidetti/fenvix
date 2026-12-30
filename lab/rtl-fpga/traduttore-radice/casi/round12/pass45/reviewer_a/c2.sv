interface st_if #(parameter type T = logic [7:0]) (input logic clk); logic v, r; T d; modport src(output v, d, input r); modport snk(input v, d, output r, input clk); 
 function automatic logic fire(); return v & r; endfunction endinterface
module fifo #(parameter type T = logic, parameter int D = 4) (input logic rst_n, st_if.snk i, st_if.src o);
 T mem [D]; logic [$clog2(D):0] w, r; assign i.r = (w - r) != D[$clog2(D):0]; assign o.v = w != r; assign o.d = mem[r[$clog2(D)-1:0]];
 always_ff @(posedge i.clk or negedge rst_n) if (!rst_n) {w, r} <= '0; else begin if (i.v && i.r) begin mem[w[$clog2(D)-1:0]] <= i.d; w <= w + 1'b1; end if (o.v && o.r) r <= r + 1'b1; end
endmodule
module c2(input clk, rst_n, input [2:0] iv, input [2:0][1:0] dst, input [2:0][7:0] id, output [2:0] ir, input [3:0] or_, output [3:0] ov, output logic [3:0][9:0] od);
 typedef struct packed {logic [1:0] src; logic [7:0] d;} f_t; typedef struct packed {logic [1:0] dst; f_t f;} p_t;
 st_if #(p_t) a [3] (clk); st_if #(p_t) b [3] (clk); logic [2:0] bv, br; p_t [2:0] bd; logic [3:0][1:0] last; logic [3:0][2:0] gnt;
 for (genvar g = 0; g < 3; g++) begin : gi assign a[g].v = iv[g]; assign a[g].d = '{dst: dst[g], f: '{src: g, d: id[g]}}; assign ir[g] = a[g].r;
  fifo #(.T(p_t), .D(4)) u(.rst_n, .i(a[g]), .o(b[g])); assign bv[g] = b[g].v; assign bd[g] = b[g].d; assign b[g].r = br[g]; end
 always_comb begin gnt = '0; for (int o = 0; o < 4; o++) begin for (int k = 1; k <= 3; k++) begin automatic int j = (last[o] + k) % 3; if (bv[j] && bd[j].dst == o && !(|gnt[o])) gnt[o][j] = 1'b1; end end end
 always_comb begin br = '0; od = '0; for (int o = 0; o < 4; o++) for (int j = 0; j < 3; j++) if (gnt[o][j]) begin br[j] |= or_[o]; od[o] |= bd[j].f; end end
 for (genvar o = 0; o < 4; o++) begin assign ov[o] = |gnt[o]; always_ff @(posedge clk or negedge rst_n) if (!rst_n) last[o] <= 0; else if (ov[o] && or_[o]) unique case (gnt[o]) 3'b001: last[o] <= 0; 3'b010: last[o] <= 1; 3'b100: last[o] <= 2; endcase end
endmodule
