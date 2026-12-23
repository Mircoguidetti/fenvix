// include di chip/attributo_include/attributo_include.v (revisore gstack del giro 16)
  always @* begin
    w = 8'h00;
    (* parallel_case, full_case *)
    case (1'b1)
      wdata[0]: w = 8'h11;
      wdata[1]: w = 8'h22;
    endcase
  end
