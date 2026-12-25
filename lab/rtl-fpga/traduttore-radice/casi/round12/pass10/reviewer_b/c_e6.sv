module e6(input clk, rst, input [2:0] ev, input [7:0] d, output logic [2:0] st, output logic [7:0] o, output logic err);
 localparam [2:0] A=3'd0,B=3'd1,C=3'd2,D=3'd3; reg [2:0] cs, ns; reg [7:0] cap, tm; assign st=cs;
 always @(posedge clk or negedge rst) if (!rst) cs<=A; else cs<=ns; always @(*) begin ns=cs; o=8'h00; err=1'b0; case (cs) A: if (ev[0]) ns=B; B: begin o=cap; if (tm==0) ns=C; else if (ev[1]) ns=D; end C: begin o=~cap; if (ev[2]) ns=A; end D: begin err=1; ns = ev==3'b111 ? A : D; end default: ns=A; endcase end
 always @(posedge clk) begin if (cs==A && ns==B) begin cap<=d; tm<=d[3:0]; end else if (tm!=0) tm<=tm-1; end endmodule
