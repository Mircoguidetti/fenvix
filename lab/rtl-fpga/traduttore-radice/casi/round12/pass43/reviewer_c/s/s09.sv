module s09(input clk, input rst, input v, input [7:0] d, output logic [7:0] o); // wait-less FSM one process, blocking state
 localparam [2:0] A=0,B=1,C=2; reg [2:0] st, nx; reg [7:0] c;
 always @(posedge clk) begin nx = st; case (1'b1) st==A: if (v) nx = B; st==B: begin c = c + d; if (c > 100) nx = C; end st==C: begin o <= c; c = 0; nx = A; end endcase if (rst) begin nx = A; c = 0; end st = nx; end endmodule
