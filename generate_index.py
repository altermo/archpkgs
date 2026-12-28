import os
import dataclasses
import sys
import json

@dataclasses.dataclass(frozen=True)
class Entry:
    repo: str

    filename: str
    name: str
    base: str
    version: str
    desc: str
    csize: str
    isize: str
    sha256sum: str
    pgpsig: str
    url: str
    arch: str
    builddate: str
    packager: str
    groups: list[str]=()
    md5sum: str=''
    license: list[str]=()
    replaces: list[str]=()
    conflicts: list[str]=()
    depends: list[str]=()
    provides: list[str]=()
    optdepends: list[str]=()
    makedepends: list[str]=()
    checkdepends: list[str]=()

opt_line_to_opt={'%{}%\n'.format(k.upper()):(k,v) for k,v in Entry.__annotations__.items()}

def parse_desc(fd,db_source):
    entry_args={'repo':db_source}
    it=iter(fd)
    for opt_line in it:
        opt_name,opt_type=opt_line_to_opt[opt_line]
        if opt_type==str:
            entry_args[opt_name]=next(it)[:-1]
            assert next(it)=='\n'
        else:
            assert opt_type==list[str]
            entry_args[opt_name]=tuple(i[:-1] for i in iter(lambda:next(it),'\n'))
    return Entry(**entry_args)

def main():
    out_file=sys.argv[1]
    db_paths=json.loads(sys.argv[2])

    entries={}
    for db_name,db_path in db_paths.items():
        for pathname in os.listdir(db_path):
            with open(f'{db_path}/{pathname}/desc') as f:
                entry=parse_desc(f,db_name)
                entries[entry.name]=entry

    providers={}
    for entry in entries.values():
        if not entry.provides:
            continue
        for provides in entry.provides:
            name,version=(*provides.split('=',1),None)[:2]
            providers.setdefault(name,set()).add(entry.name)

    index={
        'entries':entries,
        'providers':providers,
    }
    with open(out_file,'w') as f:
        json.dump(index,f,cls=type('JSONEncoder+',(json.JSONEncoder,),{
            'default':lambda self,o:
            dataclasses.asdict(o) if type(o)==Entry else
            sorted(o) if type(o)==set else
            super(type(self),self).default(o)
        }),sort_keys=True)

if __name__=='__main__':
    main()
