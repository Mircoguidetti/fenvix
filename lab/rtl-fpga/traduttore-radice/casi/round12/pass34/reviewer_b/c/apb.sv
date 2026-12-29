module cdc #(parameter W=8)(input logic a, b, rst_n, input logic rq, input logic [W-1:0] d, output logic bz, output logic v, output logic [W-1:0] q);
 logic rt, at; logic [1:0] r2, a2; logic [W-1:0] h; assign bz = rt ^ a2[1]; always_ff @(posedge a or negedge rst_n) if (!rst_n) begin rt <= 0; a2 <= 0; h <= 0; end else begin a2 <= {a2[0], at}; if (rq && !bz) begin rt <= ~rt; h <= d; end end
 always_ff @(posedge b or negedge rst_n) if (!rst_n) begin r2 <= 0; at <= 0; v <= 0; q <= 0; end else begin r2 <= {r2[0], rt}; v <= 0; if (r2[1] != at) begin at <= r2[1]; v <= 1; q <= h; end end
endmodule
module t(input logic pclk, uclk, presetn, psel, pen, pwr, input logic [7:0] paddr, pwd, output logic prdy, output logic [7:0] prd, led, output logic slv);
 logic bz, v; logic [7:0] q; wire acc = psel & pen; cdc c(.a(pclk), .b(uclk), .rst_n(presetn), .rq(acc & pwr & paddr == 8'h10), .d(pwd), .bz, .v, .q); assign prdy = !(acc && pwr && bz); always_comb begin slv = 0; prd = 'x; case (paddr) inside 8'h10: prd = {7'b0,bz}; [8'h20:8'h2f]: prd = paddr[3:0] * 3; default: begin slv = acc; prd = 0; end endcase end
 always_ff @(posedge uclk or negedge presetn) if (!presetn) led <= '0; else if (v) led <= led ^ q;
endmodule
