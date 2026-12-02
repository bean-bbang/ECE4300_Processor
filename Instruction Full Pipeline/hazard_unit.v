`timescale 1ns / 1ps


module hazard_unit(
    input   id_ex_memread,
    input   [4:0] id_ex_rt,
    input   [4:0] if_id_rt, if_id_rs,
    output  stall
    
    );
    
    assign stall = id_ex_memread && id_ex_rt != 0 && (id_ex_rt == if_id_rs || id_ex_rt == if_id_rt);
    //stall if latch id_ex_rt and if_id_rs are the same
    
endmodule
