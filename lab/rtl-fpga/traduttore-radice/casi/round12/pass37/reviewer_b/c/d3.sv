// dual clock ram with different widths, registered read enable, write-first bypass
module d3(input ca,cb,input wea,input [3:0] aa,input [31:0] da,output logic [31:0] qa,input [5:0] ab,input reb,output logic [7:0] qb,input web,input [7:0] db);
 logic [3:0][7:0] m[16];
 always_ff @(posedge ca) begin if(wea) begin m[aa]<=da; qa<=da; end else qa<=m[aa]; end
 always_ff @(posedge cb) if(reb) qb<=m[ab[5:2]][ab[1:0]];
endmodule
