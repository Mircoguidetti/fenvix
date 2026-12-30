// fifo w/ credits, struct array, lookahead
module a08 #(parameter D=6)(input clk, rst, input push, pop, input [11:0] d, output logic [11:0] q, output logic v, output logic [2:0] cr, output logic err);
 typedef struct packed {logic [3:0] t; logic [7:0] x;} e_t; e_t m [D]; logic [$clog2(D)-1:0] w, r; logic [$clog2(D+1)-1:0] c;
 function automatic logic [$clog2(D)-1:0] nx(logic [$clog2(D)-1:0] p); return p == D-1 ? '0 : p + 1'b1; endfunction
 wire dopop = pop && c != 0, dopush = push && (c != D || dopop);
 always_ff @(posedge clk) begin if (rst) begin w <= 0; r <= 0; c <= 0; err <= 0; foreach (m[i]) m[i] <= '0; end else begin
  if (dopush) begin m[w] <= d; w <= nx(w); if (d[0]) m[w].t <= ~d[11:8]; end if (dopop) r <= nx(r); case ({dopush, dopop}) 2'b10: c <= c + 1; 2'b01: c <= c - 1; default: ; endcase if (push && !dopush) err <= 1; end end
 assign q = m[r], v = c != 0, cr = D - c;
endmodule
