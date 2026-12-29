module checked_logic

@interop("host")
fn input_value(which: i64) -> i64
end fn

fn main() -> i64
    let mut result: i64 = 0
    if input_value(0) == 1 and input_value(1) == 1 then result = result + 1 end if
    if input_value(0) == 1 or input_value(1) == 1 then result = result + 2 end if
    if input_value(2) as bool then result = result + 4 end if
    return result
end fn
