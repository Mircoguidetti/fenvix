// dual port sram w byte enables + registered outputs + double buffer
module ram #(parameter W=32,D=16)(input logic ca,cb,input logic ea,wa,eb,input logic [W/8-1:0] be,input logic [$clog2(D)-1:0] aa,ab,input logic [W-1:0] d,output logic [W-1:0] qa,qb);
 logic [W-1:0] m [D]; always_ff @(posedge ca) if (ea) begin if (wa) for (int i=0;i<W/8;i++) if (be[i]) m[aa][i*8+:8]<=d[i*8+:8]; qa<=m[aa]; end
 always_ff @(posedge cb) if (eb) qb<=m[ab]; endmodule
module a3(input logic clk,rst,input logic we,re,flip,input logic [3:0] be,input logic [3:0] wa,ra,input logic [31:0] d,output logic [31:0] q,output logic vq);
 logic bk; logic [31:0] q0[2],q1[2]; logic rb;
 for (genvar i=0;i<2;i++) begin:g ram u(.ca(clk),.cb(clk),.ea(we&&bk==i),.wa(we),.eb(re&&bk!=i),.be,.aa(wa),.ab(ra),.d,.qa(q0[i]),.qb(q1[i])); end
 always_ff @(posedge clk) if (rst) begin bk<=0; vq<=0; rb<=0; end else begin if (flip) bk<=~bk; vq<=re; rb<=~bk; end
 assign q = vq ? q1[rb] : 'x; endmodule
