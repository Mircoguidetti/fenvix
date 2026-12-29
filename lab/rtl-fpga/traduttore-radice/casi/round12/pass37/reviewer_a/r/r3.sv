module r3(input logic ca,cb, input logic wa_,wb_, input logic [3:0] aa,ab, input logic [7:0] da,db, output logic [7:0] qa,qb);
 logic [7:0] m[16]; always @(posedge ca) begin if (wa_) m[aa]<=da; qa<=m[aa]; end always @(posedge cb) begin if (wb_) m[ab]<=db; qb<=m[ab]; end
endmodule
