module c15(input clk, rst_n, input [31:0] a, input [3:0] be, input we, input [7:0] ad, output logic [31:0] q, output logic irq); // csr
 localparam A = 8'h00, B = 8'h04, C = 8'h08; logic [31:0] ctl, cnt, cmp; wire [31:0] m = {{8{be[3]}}, {8{be[2]}}, {8{be[1]}}, {8{be[0]}}}; `define W(r) r <= (r & ~m) | (a & m)
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin ctl <= 'h3; cnt <= '0; cmp <= '1; irq <= 0; end else begin if (ctl[0]) cnt <= cnt + 1; if (cnt == cmp) irq <= ctl[1]; if (we) case (ad) A: `W(ctl); B: `W(cnt); C: begin `W(cmp); irq <= 0; end default: ; endcase end
 always_comb begin q = 'x; case (ad) A: q = ctl; B: q = cnt; C: q = cmp; default: q = '0; endcase end endmodule
