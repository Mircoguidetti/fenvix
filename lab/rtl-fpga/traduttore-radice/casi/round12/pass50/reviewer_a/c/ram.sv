module tdp #(parameter D=16, W=32)(input clka, clkb, input ea, eb, input [W/8-1:0] wa, wb, input [$clog2(D)-1:0] aa, ab, input [W-1:0] da, db, output logic [W-1:0] qa, qb);
 logic [W-1:0] m [0:D-1];
 always @(posedge clka) if (ea) begin for (int i=0;i<W/8;i=i+1) if (wa[i]) m[aa][i*8+:8] <= da[i*8+:8]; qa <= m[aa]; end
 always @(posedge clkb) if (eb) begin for (int i=0;i<W/8;i=i+1) if (wb[i]) m[ab][i*8+:8] <= db[i*8+:8]; qb <= m[ab]; end endmodule
module t(input clk, rst, input swap, we, re, input [2:0] a, b, input [3:0] be, input [31:0] d, output logic [31:0] q, output logic bank);
 always_ff @(posedge clk) if (rst) bank<=0; else if (swap) bank <= ~bank; logic [31:0] q1; logic rd; 
 tdp u(.clka(clk),.clkb(clk),.ea(we),.eb(re),.wa(be),.wb('0),.aa({bank,a}),.ab({~bank,b}),.da(d),.db('x),.qa(),.qb(q1));
 always_ff @(posedge clk) begin rd <= re; if (rd) q <= q1; end
endmodule
