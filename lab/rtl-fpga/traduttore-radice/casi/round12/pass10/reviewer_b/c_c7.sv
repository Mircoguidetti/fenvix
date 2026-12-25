module c7(input clk, rst_n, input [2:0] op, input [4:0] rs, rt, rd, input [63:0] imm, output logic [63:0] a, b, output logic [129:0] mac, output logic [3:0] nzcv);
 logic [63:0] x [32]; logic [63:0] r; logic c, v; logic signed [128:0] p;
 assign a = rs==0 ? '0 : x[rs]; assign b = op[2] ? imm : rt==0 ? '0 : x[rt];
 always_comb begin c=0; v=0; case (op[1:0]) 0: begin {c,r}=a+b; v=(a[63]==b[63])&&(r[63]!=a[63]); end 1: begin {c,r}={1'b0,a}-b; v=(a[63]!=b[63])&&(r[63]!=a[63]); end 2: r = $signed(a)>>>b[5:0]; default: r = $signed(a)<$signed(b); endcase end
 assign p = $signed(a)*$signed(b);
 always_ff @(posedge clk or negedge rst_n) if (!rst_n) begin nzcv<='0; mac<='0; end else begin nzcv<={r[63],r==0,c,v}; mac <= mac + p; end
 always_ff @(posedge clk) if (rd!=0) x[rd]<=r; endmodule
